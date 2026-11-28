# Migrator image: applies supabase/migrations (and optionally the seed / demo history) to any
# Postgres-compatible Supabase database given DATABASE_URL. It does not run a database itself;
# a full local Supabase stack still comes from `supabase start`.
#   docker build -t foodies-db-migrator .
#   docker run --rm -e DATABASE_URL="postgresql://..." [-e SEED=true] [-e DEMO_DATA=true] foodies-db-migrator
FROM alpine:3.22.2
RUN apk add --no-cache postgresql17-client && adduser -D -u 10001 app
COPY --chown=app:app supabase/migrations /db/supabase/migrations
COPY --chown=app:app supabase/seed.sql supabase/demo-data.sql /db/supabase/
COPY --chown=app:app scripts/reset-demo.sql /db/scripts/
COPY --chown=app:app docker/migrate.sh /usr/local/bin/migrate
USER app
WORKDIR /db
ENTRYPOINT ["migrate"]
