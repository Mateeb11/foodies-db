-- Chat log: conversations, messages and per-message feedback.

create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  title text not null default 'New chat',
  current_restaurant_id uuid references public.restaurants (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index conversations_user_id_idx on public.conversations (user_id, updated_at desc);

create trigger conversations_touch_updated_at
  before update on public.conversations
  for each row execute function internal.touch_updated_at();

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations (id) on delete cascade,
  user_id uuid not null default auth.uid(),
  role text not null check (role in ('user', 'assistant')),
  content text not null,
  tool_calls jsonb,
  created_at timestamptz not null default now()
);

create index messages_conversation_id_idx on public.messages (conversation_id, created_at);

-- A new message bumps the conversation's updated_at (definer: users cannot update that column directly).
create or replace function internal.bump_conversation()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.conversations set updated_at = now() where id = new.conversation_id;
  return new;
end;
$$;

revoke execute on function internal.bump_conversation() from public, anon, authenticated;

create trigger messages_bump_conversation
  after insert on public.messages
  for each row execute function internal.bump_conversation();

create table public.message_feedback (
  id uuid primary key default gen_random_uuid(),
  message_id uuid not null unique references public.messages (id) on delete cascade,
  user_id uuid not null default auth.uid(),
  helpful boolean not null,
  comment text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger message_feedback_touch_updated_at
  before update on public.message_feedback
  for each row execute function internal.touch_updated_at();

alter table public.conversations enable row level security;
alter table public.messages enable row level security;
alter table public.message_feedback enable row level security;

revoke all on public.conversations from anon, authenticated;
revoke all on public.messages from anon, authenticated;
revoke all on public.message_feedback from anon, authenticated;

grant select, insert, delete on public.conversations to authenticated;
grant update (title, current_restaurant_id) on public.conversations to authenticated;
grant select, insert on public.messages to authenticated;
grant select, insert, update on public.message_feedback to authenticated;
grant all on public.conversations to service_role;
grant all on public.messages to service_role;
grant all on public.message_feedback to service_role;

create policy conversations_select on public.conversations
  for select to authenticated
  using (user_id = (select auth.uid()) or (select internal.is_admin()));

create policy conversations_insert_own on public.conversations
  for insert to authenticated
  with check (user_id = (select auth.uid()));

create policy conversations_update_own on public.conversations
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy conversations_delete_own on public.conversations
  for delete to authenticated
  using (user_id = (select auth.uid()));

create policy messages_select on public.messages
  for select to authenticated
  using (user_id = (select auth.uid()) or (select internal.is_admin()));

create policy messages_insert_own on public.messages
  for insert to authenticated
  with check (
    user_id = (select auth.uid())
    and exists (
      select 1 from public.conversations c
      where c.id = conversation_id and c.user_id = (select auth.uid())
    )
  );

create policy message_feedback_select on public.message_feedback
  for select to authenticated
  using (user_id = (select auth.uid()) or (select internal.is_admin()));

create policy message_feedback_insert_own on public.message_feedback
  for insert to authenticated
  with check (
    user_id = (select auth.uid())
    and exists (
      select 1
      from public.messages m
      join public.conversations c on c.id = m.conversation_id
      where m.id = message_id and m.role = 'assistant' and c.user_id = (select auth.uid())
    )
  );

create policy message_feedback_update_own on public.message_feedback
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (
    user_id = (select auth.uid())
    and exists (
      select 1
      from public.messages m
      join public.conversations c on c.id = m.conversation_id
      where m.id = message_id and m.role = 'assistant' and c.user_id = (select auth.uid())
    )
  );
