-- Structure: tables, views, RLS everywhere, anon has nothing, definer functions are locked down.
begin;
create extension if not exists pgtap with schema extensions;
select plan(16);

select tables_are('public', array[
  'profiles', 'restaurants', 'menu_items', 'conversations', 'messages', 'message_feedback',
  'user_preferences', 'orders', 'order_items', 'ratings', 'user_summaries', 'agent_settings'
]);
select views_are('public', array['rated_items', 'taste_affinity', 'conversation_overview', 'user_overview']);
select has_schema('internal');
select has_schema('adk');

select is(
  (select count(*)::int from pg_class c join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity),
  0, 'every public table has RLS enabled');

select is(
  (select count(*)::int from pg_class c join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public' and c.relkind = 'v'
     and not coalesce(c.reloptions @> array['security_invoker=true'], false)),
  0, 'every public view is security_invoker');

select is(
  (select count(*)::int from information_schema.role_table_grants
   where grantee = 'anon' and table_schema = 'public'),
  0, 'anon has no table or view privileges in public');

select is(
  (select count(*)::int from pg_proc p join pg_namespace n on n.oid = p.pronamespace
   where n.nspname in ('public', 'internal') and has_function_privilege('anon', p.oid, 'execute')),
  0, 'anon cannot execute any public or internal function');

select is(
  (select count(*)::int from pg_proc p join pg_namespace n on n.oid = p.pronamespace
   where n.nspname in ('public', 'internal') and p.prosecdef
     and not coalesce(p.proconfig @> array['search_path=""'], false)),
  0, 'every security definer function pins search_path to empty');

select ok(not has_schema_privilege('anon', 'internal', 'usage'), 'anon cannot use schema internal');
select ok(not has_schema_privilege('authenticated', 'adk', 'usage'), 'authenticated cannot use schema adk');
select ok(not has_schema_privilege('anon', 'adk', 'usage'), 'anon cannot use schema adk');

-- anon really cannot read anything, not even menus
set local role anon;
select throws_ok('select * from public.restaurants', '42501', null, 'anon cannot read restaurants');
select throws_ok('select * from public.menu_items', '42501', null, 'anon cannot read menu items');
select throws_ok('select * from public.taste_affinity', '42501', null, 'anon cannot read taste_affinity');
reset role;

-- signed-in users can read menus
select set_config('request.jwt.claims', '{"sub": "00000000-0000-4000-a000-000000000021", "role": "authenticated"}', true);
set local role authenticated;
select ok((select count(*) from public.menu_items) > 0, 'authenticated users can read menu items');
reset role;

select * from finish();
rollback;
