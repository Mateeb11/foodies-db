-- Restaurants and their menus. Read-only for signed-in users; written by seed/migrations only.

create table public.restaurants (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name text not null,
  name_ar text not null,
  cuisine text not null check (
    cuisine in ('indian', 'burger', 'italian', 'saudi', 'lebanese', 'japanese', 'healthy', 'cafe')
  ),
  description text not null,
  district text not null,
  lat double precision not null,
  lng double precision not null,
  geofence_m integer not null default 150 check (geofence_m between 25 and 1000),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.menu_items (
  id uuid primary key default gen_random_uuid(),
  restaurant_id uuid not null references public.restaurants (id) on delete cascade,
  slug text not null,
  name text not null,
  name_ar text not null,
  description text not null,
  category text not null check (category in ('starter', 'main', 'side', 'drink', 'dessert')),
  price numeric(8, 2) not null check (price > 0),
  is_vegetarian boolean not null,
  is_vegan boolean not null default false,
  spice_level smallint not null default 0 check (spice_level between 0 and 3),
  ingredients text[] not null,
  allergens text[] not null default '{}' check (
    allergens <@ array[
      'gluten', 'dairy', 'egg', 'peanut', 'tree_nut', 'sesame', 'soy', 'fish', 'shellfish', 'mustard'
    ]::text[]
  ),
  dish_family text not null,
  tags text[] not null default '{}',
  is_available boolean not null default true,
  created_at timestamptz not null default now(),
  unique (restaurant_id, slug),
  check (not is_vegan or is_vegetarian)
);

create index menu_items_restaurant_id_idx on public.menu_items (restaurant_id);

alter table public.restaurants enable row level security;
alter table public.menu_items enable row level security;

revoke all on public.restaurants from anon, authenticated;
revoke all on public.menu_items from anon, authenticated;
grant select on public.restaurants to authenticated;
grant select on public.menu_items to authenticated;
grant all on public.restaurants to service_role;
grant all on public.menu_items to service_role;

create policy restaurants_select on public.restaurants
  for select to authenticated using (true);

create policy menu_items_select on public.menu_items
  for select to authenticated using (true);
