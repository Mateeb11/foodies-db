---
name: schema-sync
description: Procedure for changing the Foodies database safely. Use whenever a change touches supabase/schemas, supabase/migrations, supabase/seed.sql, tables, columns, views, RPCs/functions, grants, RLS policies or Vault usage in the public schema — including "add a column", "new view", "rename field", "change access", "add a menu item". Covers change classification, expand-then-contract, migration generation, tests, SCHEMA_VERSION and foodies-core impact.
---

# schema-sync

## Shared contract (foodies-db ↔ foodies-core)

- The exposed schema is `public` only. `internal` (helpers) and `adk` (agent session store) are never
  exposed through PostgREST and never modelled in foodies-core.
- foodies-core's pydantic models mirror the exposed tables and views. Every exposed-surface change needs a
  matching change there (see `docs/` / the database contract).
- `supabase/SCHEMA_VERSION` (an integer) bumps on every change to the exposed surface.
- foodies-core declares the SCHEMA_VERSION it supports (`SUPPORTED_SCHEMA_VERSION` in `foodies_core/__init__.py`).
- Breaking changes go expand-then-contract: ship the new shape alongside the old, migrate consumers
  (foodies-core, then foodies-agent), then remove the old shape in a later migration.

## Procedure

1. **Classify the change.**
   - *Internal-only*: only `internal.*` objects, function bodies with unchanged signatures, indexes,
     triggers. No SCHEMA_VERSION bump.
   - *Additive*: new table/view/column/function in `public`, nullable or defaulted. Bump SCHEMA_VERSION.
   - *Breaking*: drop/rename a column, view or function; change a type, nullability or signature; tighten
     access. Bump SCHEMA_VERSION and split into two changes: **expand** (add new, keep old, backfill) and
     **contract** (drop old, after foodies-core and foodies-agent moved).
2. **Edit the declarative files** in `supabase/schemas/*.sql`. Respect file order: a file may only reference
   objects from files that sort before it. Never edit an applied migration.
3. **Generate the migration** (uses a shadow database in Docker; the local stack can stay running):
   ```sh
   supabase db schema declarative sync --no-apply --name <short_snake_name>
   ```
4. **Review the generated file in `supabase/migrations/`** and add by hand what the declarative diff misses:
   - triggers on `auth.users` (and anything else in `auth`/`storage`/`vault`)
   - grants, revokes, column grants, `alter default privileges`
   - view options (`security_invoker`, `security_barrier`)
   - data changes and backfills
   - comments, publication changes
5. **Rebuild and test:**
   ```sh
   supabase db reset
   supabase test db
   supabase db schema declarative sync --no-apply --name check   # must say "No schema changes found";
                                                                 # if it writes a *_check.sql file, that is drift: fix the schema files, delete the file
   ```
6. **Access changes** (grants, policies, views that share data): update `docs/access.md` AND add or change
   the matching pgTAP test in `supabase/tests/`. Every row in access.md has a test.
7. **Exposed changes**: bump `supabase/SCHEMA_VERSION` and add a `## Core impact` section to the commit/PR
   description listing new/changed/removed tables, columns, views and RPCs, and whether it is expand or contract.
8. **Names check**: run `scripts/check-names.sh` before committing.

## Security rules (do not break)

- Every table has RLS enabled and explicit per-table grants. `anon` gets nothing except what the access
  matrix says (restaurants and menu items are readable by `authenticated` only).
- A user only ever sees their own preferences, orders, ratings, conversations and messages; the platform
  admin (`app_metadata.role = 'platform_admin'`, checked by `internal.is_admin()`) can read all of them.
- Provider API keys live in Supabase Vault. They are written and read only through `security definer`
  RPCs; no RPC ever returns a secret to an `authenticated` caller.
- Every `security definer` function: `set search_path = ''`, fully qualified names, execute revoked from
  `public` and `anon`, granted only to the roles that need it.
- Policies wrap helpers so they are evaluated once: `(select internal.is_admin())`, `(select auth.uid())`.
