-- Admin-only settings and summaries; provider keys in Vault are never readable by users.
begin;
create extension if not exists pgtap with schema extensions;
select plan(24);

insert into auth.users (id, email) values ('00000008-0000-4000-a000-00000000000a', 'a8@test.local');

-- regular user
select set_config('request.jwt.claims', '{"sub": "00000008-0000-4000-a000-00000000000a", "role": "authenticated", "app_metadata": {}}', true);
set local role authenticated;
select is((select count(*)::int from public.agent_settings), 0, 'a user cannot read agent settings');
update public.agent_settings set genui_enabled = false;
select throws_ok($$insert into public.user_summaries (user_id, summary, model)
  values ('00000008-0000-4000-a000-00000000000a', 'x', 'm')$$, '42501', null, 'a user cannot write summaries');
select throws_ok($$select public.set_provider_key('openai', 'fake-key-user')$$, '42501', null, 'a user cannot set a key');
select throws_ok($$select * from public.provider_key_status()$$, '42501', null, 'a user cannot see key status');
select throws_ok($$select public.delete_provider_key('openai')$$, '42501', null, 'a user cannot delete a key');
select throws_ok($$select public.get_provider_key('openai')$$, '42501', null, 'a user cannot call get_provider_key');
select throws_ok($$select * from vault.decrypted_secrets$$, '42501', null, 'a user cannot read vault directly');
reset role;
select is((select genui_enabled from public.agent_settings), true, 'a user''s update of settings has no effect');

-- admin
select set_config('request.jwt.claims', '{"sub": "00000000-0000-4000-a000-000000000001", "role": "authenticated", "app_metadata": {"role": "platform_admin"}}', true);
set local role authenticated;
select is((select count(*)::int from public.agent_settings), 1, 'admin reads agent settings');
select is((select model from public.agent_settings), 'google/gemini-3.5-flash-lite', 'default model is Gemini Flash-Lite');
select ok((select persona_prompt like 'You are Foodies,%Saudi Arabic voice%' from public.agent_settings), 'default persona is seeded');
select lives_ok($$update public.agent_settings set genui_enabled = false, model = 'google/gemini-3.8-pro'$$, 'admin updates settings');
select is((select model from public.agent_settings), 'google/gemini-3.8-pro', 'the update sticks');
select lives_ok($$insert into public.user_summaries (user_id, summary, model)
  values ('00000008-0000-4000-a000-00000000000a', 'Likes spice.', 'm')$$, 'admin writes summaries');

select lives_ok($$select public.set_provider_key('openai', 'fake-key-first')$$, 'admin stores a key');
select lives_ok($$select public.set_provider_key('openai', 'fake-key-second')$$, 'admin replaces a key');
select results_eq($$select provider, has_key from public.provider_key_status()$$,
  $$values ('gemini', false), ('openai', true), ('anthropic', false)$$, 'status shows which keys exist');
select is(
  (select count(*)::int from information_schema.routines r
   join information_schema.parameters p on p.specific_name = r.specific_name
   where r.routine_schema = 'public' and r.routine_name = 'provider_key_status' and p.parameter_mode = 'OUT'
     and p.parameter_name not in ('provider', 'has_key', 'updated_at')),
  0, 'provider_key_status returns no key column');
select throws_ok($$select public.set_provider_key('openrouter', 'fake-key')$$, '22023', null, 'unknown provider is refused');
select throws_ok($$select public.get_provider_key('openai')$$, '42501', null, 'even admin cannot read a key');
reset role;

select is((select count(*)::int from vault.secrets where name = 'provider_key_openai'), 1, 'one Vault secret per provider');

-- service role (the agent server)
set local role service_role;
select is(public.get_provider_key('openai'), 'fake-key-second', 'service role reads the current key');
select is(public.get_provider_key('gemini'), null, 'missing key is null');
reset role;

select set_config('request.jwt.claims', '{"sub": "00000000-0000-4000-a000-000000000001", "role": "authenticated", "app_metadata": {"role": "platform_admin"}}', true);
set local role authenticated;
select public.delete_provider_key('openai');
select is((select has_key from public.provider_key_status() where provider = 'openai'), false, 'admin deletes a key');
reset role;

select * from finish();
rollback;
