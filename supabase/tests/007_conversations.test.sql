-- Conversations, messages and feedback: own-or-admin visibility, feedback only on own assistant messages.
begin;
create extension if not exists pgtap with schema extensions;
select plan(16);

insert into auth.users (id, email) values
  ('00000007-0000-4000-a000-00000000000a', 'a7@test.local'),
  ('00000007-0000-4000-a000-00000000000b', 'b7@test.local');

-- user A
select set_config('request.jwt.claims', '{"sub": "00000007-0000-4000-a000-00000000000a", "role": "authenticated", "app_metadata": {}}', true);
set local role authenticated;

select lives_ok($$insert into public.conversations (id, title) values ('00000007-0000-4000-c000-000000000001', 'Lunch')$$,
  'a user can start a conversation (user_id defaults to auth.uid())');
select throws_ok($$insert into public.conversations (user_id, title) values ('00000007-0000-4000-a000-00000000000b', 'Spoof')$$,
  '42501', null, 'a user cannot create a conversation for someone else');
select lives_ok($$insert into public.messages (id, conversation_id, role, content) values
  ('00000007-0000-4000-d000-000000000001', '00000007-0000-4000-c000-000000000001', 'user', 'Hi'),
  ('00000007-0000-4000-d000-000000000002', '00000007-0000-4000-c000-000000000001', 'assistant', 'Hello! Hungry?')$$,
  'a user can log messages in their own conversation');
select throws_ok($$insert into public.message_feedback (message_id, helpful) values ('00000007-0000-4000-d000-000000000001', true)$$,
  '42501', null, 'feedback on a user message is refused');
select lives_ok($$insert into public.message_feedback (message_id, helpful) values ('00000007-0000-4000-d000-000000000002', true)$$,
  'feedback on an assistant message in an own conversation');
select lives_ok($$update public.message_feedback set helpful = false, comment = 'Too long'
  where message_id = '00000007-0000-4000-d000-000000000002'$$, 'feedback can be changed');
select results_eq($$select message_count, helpful_count, unhelpful_count from public.conversation_overview
  where id = '00000007-0000-4000-c000-000000000001'$$, $$values (2, 0, 1)$$, 'conversation_overview counts');
select lives_ok($$update public.conversations set title = 'Dinner' where id = '00000007-0000-4000-c000-000000000001'$$,
  'a user can rename their conversation');
select throws_ok($$update public.conversations set user_id = '00000007-0000-4000-a000-00000000000b'$$,
  '42501', null, 'a user cannot reassign a conversation');
select throws_ok($$update public.messages set content = 'edited'$$, '42501', null, 'messages are append-only');

-- user B
select set_config('request.jwt.claims', '{"sub": "00000007-0000-4000-a000-00000000000b", "role": "authenticated", "app_metadata": {}}', true);
select is((select count(*)::int from public.conversations where id = '00000007-0000-4000-c000-000000000001'), 0,
  'another user cannot see A''s conversation');
select is((select count(*)::int from public.messages where conversation_id = '00000007-0000-4000-c000-000000000001'), 0,
  'another user cannot read A''s messages');
select throws_ok($$insert into public.messages (conversation_id, role, content)
  values ('00000007-0000-4000-c000-000000000001', 'user', 'intrude')$$, '42501', null,
  'another user cannot post into A''s conversation');

-- admin
select set_config('request.jwt.claims', '{"sub": "00000000-0000-4000-a000-000000000001", "role": "authenticated", "app_metadata": {"role": "platform_admin"}}', true);
select is((select count(*)::int from public.messages where conversation_id = '00000007-0000-4000-c000-000000000001'), 2,
  'admin reads every conversation log');
select is((select count(*)::int from public.message_feedback where message_id = '00000007-0000-4000-d000-000000000002'), 1,
  'admin reads feedback');

-- A deletes the conversation; messages cascade
select set_config('request.jwt.claims', '{"sub": "00000007-0000-4000-a000-00000000000a", "role": "authenticated", "app_metadata": {}}', true);
delete from public.conversations where id = '00000007-0000-4000-c000-000000000001';
reset role;
select is((select count(*)::int from public.messages where conversation_id = '00000007-0000-4000-c000-000000000001'), 0,
  'deleting a conversation removes its messages');

select * from finish();
rollback;
