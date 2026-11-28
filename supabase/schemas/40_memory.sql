-- Long-term memory: stated preferences (never overwritten), orders, order lines and per-item ratings.
-- Clients can only read these tables; every write goes through the RPCs in 70_rpcs.sql.

create table public.user_preferences (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  kind text not null check (
    kind in ('allergy', 'diet', 'like', 'dislike', 'budget', 'spice', 'cuisine', 'other')
  ),
  subject text not null,
  value text,
  strength smallint not null default 1 check (strength between -2 and 2),
  status text not null default 'active' check (status in ('active', 'superseded', 'retracted')),
  superseded_by uuid references public.user_preferences (id),
  source text not null default 'stated' check (source in ('stated', 'inferred')),
  evidence text,
  conversation_id uuid references public.conversations (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index user_preferences_one_active_idx
  on public.user_preferences (user_id, kind, subject)
  where status = 'active';

create trigger user_preferences_touch_updated_at
  before update on public.user_preferences
  for each row execute function internal.touch_updated_at();

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  restaurant_id uuid not null references public.restaurants (id),
  conversation_id uuid references public.conversations (id) on delete set null,
  status text not null default 'draft' check (status in ('draft', 'confirmed', 'cancelled')),
  total numeric(8, 2) not null,
  created_at timestamptz not null default now(),
  confirmed_at timestamptz,
  check ((status = 'confirmed') = (confirmed_at is not null))
);

create index orders_user_id_idx on public.orders (user_id, created_at desc);

create table public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders (id) on delete cascade,
  menu_item_id uuid not null references public.menu_items (id),
  name text not null,
  unit_price numeric(8, 2) not null,
  quantity smallint not null check (quantity between 1 and 20),
  note text,
  line_total numeric(8, 2) generated always as (unit_price * quantity) stored
);

create index order_items_order_id_idx on public.order_items (order_id);

create table public.ratings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  order_item_id uuid not null unique references public.order_items (id) on delete cascade,
  menu_item_id uuid not null references public.menu_items (id),
  stars smallint not null check (stars between 1 and 5),
  comment text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index ratings_user_id_idx on public.ratings (user_id);

create trigger ratings_touch_updated_at
  before update on public.ratings
  for each row execute function internal.touch_updated_at();

-- AI-generated profile summary cache, admin only.
create table public.user_summaries (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  summary text not null,
  model text not null,
  generated_at timestamptz not null default now()
);

alter table public.user_preferences enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.ratings enable row level security;
alter table public.user_summaries enable row level security;

revoke all on public.user_preferences from anon, authenticated;
revoke all on public.orders from anon, authenticated;
revoke all on public.order_items from anon, authenticated;
revoke all on public.ratings from anon, authenticated;
revoke all on public.user_summaries from anon, authenticated;

grant select on public.user_preferences to authenticated;
grant select on public.orders to authenticated;
grant select on public.order_items to authenticated;
grant select on public.ratings to authenticated;
grant select, insert, update on public.user_summaries to authenticated;
grant all on public.user_preferences to service_role;
grant all on public.orders to service_role;
grant all on public.order_items to service_role;
grant all on public.ratings to service_role;
grant all on public.user_summaries to service_role;

create policy user_preferences_select on public.user_preferences
  for select to authenticated
  using (user_id = (select auth.uid()) or (select internal.is_admin()));

create policy orders_select on public.orders
  for select to authenticated
  using (user_id = (select auth.uid()) or (select internal.is_admin()));

create policy order_items_select on public.order_items
  for select to authenticated
  using (exists (select 1 from public.orders o where o.id = order_id));

create policy ratings_select on public.ratings
  for select to authenticated
  using (user_id = (select auth.uid()) or (select internal.is_admin()));

create policy user_summaries_admin_select on public.user_summaries
  for select to authenticated using ((select internal.is_admin()));

create policy user_summaries_admin_insert on public.user_summaries
  for insert to authenticated with check ((select internal.is_admin()));

create policy user_summaries_admin_update on public.user_summaries
  for update to authenticated
  using ((select internal.is_admin()))
  with check ((select internal.is_admin()));
