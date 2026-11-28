-- Single-row agent configuration. Admins read/update it; the agent reads it with the service role.

create table public.agent_settings (
  id smallint primary key default 1 check (id = 1),
  provider text not null default 'openrouter' check (provider in ('openrouter', 'gemini', 'openai', 'anthropic')),
  model text not null default 'google/gemini-3.8-flash',
  reasoning_effort text default 'low' check (reasoning_effort in ('low', 'medium', 'high')),
  thinking_enabled boolean not null default false,
  thinking_budget integer check (thinking_budget is null or thinking_budget between 128 and 32768),
  genui_enabled boolean not null default true,
  persona_prompt text not null,
  updated_at timestamptz not null default now(),
  updated_by uuid references public.profiles (id) on delete set null
);

create trigger agent_settings_touch_updated_at
  before update on public.agent_settings
  for each row execute function internal.touch_updated_at();

alter table public.agent_settings enable row level security;

revoke all on public.agent_settings from anon, authenticated;
grant select, update on public.agent_settings to authenticated;
grant all on public.agent_settings to service_role;

create policy agent_settings_admin_select on public.agent_settings
  for select to authenticated using ((select internal.is_admin()));

create policy agent_settings_admin_update on public.agent_settings
  for update to authenticated
  using ((select internal.is_admin()))
  with check ((select internal.is_admin()));
