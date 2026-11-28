-- Preferences: remember -> supersede chain, identical no-op, retract, isolation, no direct writes.
begin;
create extension if not exists pgtap with schema extensions;
select plan(18);

insert into auth.users (id, email) values
  ('00000003-0000-4000-a000-00000000000a', 'a3@test.local'),
  ('00000003-0000-4000-a000-00000000000b', 'b3@test.local');

-- user A
select set_config('request.jwt.claims', '{"sub": "00000003-0000-4000-a000-00000000000a", "role": "authenticated", "app_metadata": {}}', true);
set local role authenticated;

select is((select status from public.remember_preference('spice', 'spice', 1::smallint, '2')),
  'active', 'remember inserts an active preference');
select is((select value from public.remember_preference('spice', 'Spice', 1::smallint, '3', 'stated', 'Make it hotter')),
  '3', 'remembering a changed value returns the new row (subject is normalised)');
select is((select count(*)::int from public.user_preferences where kind = 'spice'), 2,
  'the old row is kept as history');
select is((select status from public.user_preferences where kind = 'spice' and value = '2'), 'superseded',
  'the old row is superseded');
select is(
  (select superseded_by from public.user_preferences where kind = 'spice' and value = '2'),
  (select id from public.user_preferences where kind = 'spice' and value = '3'),
  'superseded_by points at the replacement');
select is((select count(*)::int from public.user_preferences where kind = 'spice' and status = 'active'), 1,
  'exactly one active row per (kind, subject)');

select is(
  (select id from public.remember_preference('spice', 'spice', 1::smallint, '3')),
  (select id from public.user_preferences where kind = 'spice' and value = '3'),
  'remembering an identical preference returns the existing row');
select is((select count(*)::int from public.user_preferences), 2, 'identical remember adds no row');

select lives_ok($$select public.remember_preference('allergy', 'peanut', (-2)::smallint)$$, 'remember an allergy');
select throws_ok($$select public.remember_preference('mood', 'happy')$$, '22023', null, 'invalid kind is refused');
select throws_ok($$select public.remember_preference('like', 'x', 5::smallint)$$, '22023', null, 'out-of-range strength is refused');
select throws_ok($$insert into public.user_preferences (user_id, kind, subject)
  values ('00000003-0000-4000-a000-00000000000a', 'like', 'beef')$$, '42501', null, 'no direct inserts');
select throws_ok($$update public.user_preferences set status = 'retracted'$$, '42501', null, 'no direct updates');

select is((select status from public.retract_preference(
  (select id from public.user_preferences where kind = 'allergy'))), 'retracted', 'retract marks the row retracted');
select throws_ok($$select public.retract_preference((select id from public.user_preferences where kind = 'allergy'))$$,
  'P0002', null, 'retracting a non-active row is not found');

-- user B cannot see or retract A's preferences
reset role;
select set_config('test.a_pref',
  (select id::text from public.user_preferences where user_id = '00000003-0000-4000-a000-00000000000a' and status = 'active' limit 1), true);
select set_config('request.jwt.claims', '{"sub": "00000003-0000-4000-a000-00000000000b", "role": "authenticated", "app_metadata": {}}', true);
set local role authenticated;
select is((select count(*)::int from public.user_preferences where user_id = '00000003-0000-4000-a000-00000000000a'), 0,
  'another user cannot read A''s preferences');
select throws_ok($$select public.retract_preference(current_setting('test.a_pref')::uuid)$$,
  'P0002', null, 'another user cannot retract A''s preference');
reset role;

-- admin sees A's history
select set_config('request.jwt.claims', '{"sub": "00000000-0000-4000-a000-000000000001", "role": "authenticated", "app_metadata": {"role": "platform_admin"}}', true);
set local role authenticated;
select is((select count(*)::int from public.user_preferences where user_id = '00000003-0000-4000-a000-00000000000a'), 3,
  'admin reads every user''s preference history');
reset role;

select * from finish();
rollback;
