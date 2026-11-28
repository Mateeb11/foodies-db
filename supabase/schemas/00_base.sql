-- Schemas and shared helpers.
-- public   : exposed through PostgREST (app tables, views, RPCs)
-- internal : helpers used by policies and RPCs, never exposed
-- adk      : owned by postgres; the agent's session store creates its own tables here

create schema if not exists internal;
create schema if not exists adk;

revoke all on schema internal from public, anon;
grant usage on schema internal to authenticated, service_role;
revoke all on schema adk from public, anon, authenticated;

-- True when the caller's JWT carries app_metadata.role = 'platform_admin'.
create or replace function internal.is_admin()
returns boolean
language sql
stable
set search_path = ''
as $$
  select coalesce(auth.jwt() -> 'app_metadata' ->> 'role', '') = 'platform_admin'
$$;

create or replace function internal.touch_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- Kitchen status is derived from confirmed_at: served 30 s after confirmation (mirrored in foodies-core).
create or replace function internal.order_is_served(confirmed_at timestamptz)
returns boolean
language sql
stable
set search_path = ''
as $$
  select confirmed_at is not null and confirmed_at <= now() - interval '30 seconds'
$$;

revoke execute on function internal.is_admin() from public, anon;
revoke execute on function internal.touch_updated_at() from public, anon;
revoke execute on function internal.order_is_served(timestamptz) from public, anon;
grant execute on function internal.is_admin() to authenticated, service_role;
grant execute on function internal.order_is_served(timestamptz) to authenticated, service_role;
