#!/bin/sh
# Apply foodies-db migrations (and optionally the seed / demo history) to the database in DATABASE_URL.
# Applied versions are recorded in supabase_migrations.schema_migrations, the same table the Supabase CLI
# uses, so re-running is safe and `supabase db push` agrees on what is already applied.
set -eu
: "${DATABASE_URL:?set DATABASE_URL (a privileged Postgres connection string)}"
SEED="${SEED:-false}"            # true: load supabase/seed.sql (demo users, restaurants, menus) on a fresh database
DEMO_DATA="${DEMO_DATA:-false}"  # true: run scripts/reset-demo.sql (recorded demo history; needs the agent's adk tables)

run() { psql "$DATABASE_URL" -X -q -v ON_ERROR_STOP=1 "$@"; }

run -c "create schema if not exists supabase_migrations;
        create table if not exists supabase_migrations.schema_migrations (version text primary key, statements text[], name text);"

for f in /db/supabase/migrations/*.sql; do
  base=$(basename "$f" .sql); version=${base%%_*}; name=${base#*_}
  if [ "$(run -tAc "select 1 from supabase_migrations.schema_migrations where version = '$version'")" = "1" ]; then
    echo "migration $base: already applied"
    continue
  fi
  echo "migration $base: applying"
  run -1 -f "$f" -c "insert into supabase_migrations.schema_migrations (version, name) values ('$version', '$name')"
done

if [ "$SEED" = "true" ]; then
  if [ "$(run -tAc "select count(*) > 0 from public.restaurants")" = "t" ]; then
    echo "seed: skipped (the database already has data; the seed is for a fresh database only)"
  else
    echo "seed: loading supabase/seed.sql"
    run -1 -f /db/supabase/seed.sql >/dev/null
  fi
fi

if [ "$DEMO_DATA" = "true" ]; then
  echo "demo data: running scripts/reset-demo.sql"
  run -f /db/scripts/reset-demo.sql
fi

echo "done"
