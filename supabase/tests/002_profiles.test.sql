-- Profiles: created by the signup trigger, own-or-admin visibility, only display_name/locale editable.
begin;
create extension if not exists pgtap with schema extensions;
select plan(9);

insert into auth.users (id, email, raw_user_meta_data) values
  ('00000002-0000-4000-a000-00000000000a', 'a2@test.local', '{"display_name": "Alice"}'),
  ('00000002-0000-4000-a000-00000000000b', 'b2@test.local', '{}');

select is((select display_name from public.profiles where id = '00000002-0000-4000-a000-00000000000a'),
  'Alice', 'signup trigger creates a profile with the display name');
select is((select display_name from public.profiles where id = '00000002-0000-4000-a000-00000000000b'),
  'b2', 'display name falls back to the email local part');
select is((select locale from public.profiles where id = '00000002-0000-4000-a000-00000000000a'),
  'en', 'locale defaults to en');

-- user A
select set_config('request.jwt.claims', '{"sub": "00000002-0000-4000-a000-00000000000a", "role": "authenticated", "app_metadata": {}}', true);
set local role authenticated;
select results_eq('select id from public.profiles',
  $$values ('00000002-0000-4000-a000-00000000000a'::uuid)$$, 'a user sees only their own profile');
select lives_ok($$update public.profiles set display_name = 'Ali', locale = 'ar'
  where id = '00000002-0000-4000-a000-00000000000a'$$, 'a user can update display_name and locale');
select throws_ok($$update public.profiles set email = 'x@y.z' where id = '00000002-0000-4000-a000-00000000000a'$$,
  '42501', null, 'a user cannot change their email');
update public.profiles set display_name = 'Hacked' where id = '00000002-0000-4000-a000-00000000000b';
reset role;
select is((select display_name from public.profiles where id = '00000002-0000-4000-a000-00000000000b'),
  'b2', 'a user cannot update another profile');

-- admin
select set_config('request.jwt.claims', '{"sub": "00000000-0000-4000-a000-000000000001", "role": "authenticated", "app_metadata": {"role": "platform_admin"}}', true);
set local role authenticated;
select ok((select count(*) from public.profiles where id::text like '00000002-%') = 2, 'admin sees every profile');
select ok((select count(*) from public.profiles) >= 10, 'admin sees seeded profiles too');
reset role;

select * from finish();
rollback;
