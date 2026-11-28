-- Read models. All views are security_invoker, so the caller's RLS on the base tables applies.

-- One row per rating, with the context needed to explain a recommendation.
create view public.rated_items with (security_invoker = true) as
select
  r.user_id,
  r.id as rating_id,
  r.stars,
  r.comment,
  r.created_at as rated_at,
  oi.order_id,
  r.order_item_id,
  r.menu_item_id,
  mi.name as item_name,
  mi.restaurant_id,
  rest.name as restaurant_name,
  rest.cuisine,
  mi.dish_family,
  mi.tags,
  mi.spice_level,
  mi.category
from public.ratings r
join public.order_items oi on oi.id = r.order_item_id
join public.menu_items mi on mi.id = r.menu_item_id
join public.restaurants rest on rest.id = mi.restaurant_id;

-- Portable taste profile: per user x attribute, recency-weighted.
--   ratings            -> (stars - 3) / 2      weighted exp(-age_days / 45)
--   unrated order line -> +0.25                weighted exp(-age_days / 45)
--   like/dislike pref  -> term = subject       strength / 2, no decay
--   cuisine pref       -> cuisine = subject    strength / 2, no decay
--   spice affinity comes from starters and mains only (drinks, sides and desserts are mostly spice 0
--   and would otherwise read as a taste for mild food)
create view public.taste_affinity with (security_invoker = true) as
with item_signals as (
  select
    ri.user_id, ri.cuisine, ri.dish_family, ri.tags, ri.spice_level, ri.category,
    (ri.stars - 3) / 2.0 as signal,
    ri.rated_at as ts
  from public.rated_items ri
  union all
  select
    o.user_id, rest.cuisine, mi.dish_family, mi.tags, mi.spice_level, mi.category,
    0.25 as signal,
    o.confirmed_at as ts
  from public.orders o
  join public.order_items oi on oi.order_id = o.id
  join public.menu_items mi on mi.id = oi.menu_item_id
  join public.restaurants rest on rest.id = o.restaurant_id
  where o.status = 'confirmed'
    and not exists (select 1 from public.ratings r where r.order_item_id = oi.id)
),
weighted as (
  select
    s.user_id, s.cuisine, s.dish_family, s.tags, s.spice_level, s.category, s.signal, s.ts,
    exp(-extract(epoch from (now() - s.ts)) / 86400 / 45) as weight
  from item_signals s
),
signals as (
  select user_id, 'dish_family' as attribute_type, dish_family as attribute_value, signal, weight, ts
  from weighted
  union all
  select user_id, 'cuisine' as attribute_type, cuisine as attribute_value, signal, weight, ts from weighted
  union all
  select user_id, 'spice' as attribute_type, spice_level::text as attribute_value, signal, weight, ts
  from weighted where category in ('starter', 'main')
  union all
  select w.user_id, 'tag' as attribute_type, t.tag as attribute_value, w.signal, w.weight, w.ts
  from weighted w cross join lateral unnest(w.tags) as t (tag)
  union all
  select
    p.user_id,
    case when p.kind = 'cuisine' then 'cuisine' else 'term' end as attribute_type,
    p.subject as attribute_value,
    p.strength / 2.0 as signal,
    1::numeric as weight,
    p.created_at as ts
  from public.user_preferences p
  where p.status = 'active' and p.kind in ('like', 'dislike', 'cuisine')
)
select
  user_id,
  attribute_type,
  attribute_value,
  round(sum(signal * weight), 3)::numeric(6, 3) as score,
  count(*)::int as signals,
  max(ts) as last_signal_at
from signals
group by user_id, attribute_type, attribute_value;

-- Conversation list for the user's sidebar and the admin log.
create view public.conversation_overview with (security_invoker = true) as
select
  c.id,
  c.user_id,
  p.email,
  p.display_name,
  c.title,
  c.current_restaurant_id,
  c.created_at,
  c.updated_at,
  (select count(*) from public.messages m where m.conversation_id = c.id)::int as message_count,
  (
    select count(*) from public.message_feedback f
    join public.messages m on m.id = f.message_id
    where m.conversation_id = c.id and f.helpful
  )::int as helpful_count,
  (
    select count(*) from public.message_feedback f
    join public.messages m on m.id = f.message_id
    where m.conversation_id = c.id and not f.helpful
  )::int as unhelpful_count
from public.conversations c
join public.profiles p on p.id = c.user_id;

-- One row per user (admins see everyone, users see themselves).
create view public.user_overview with (security_invoker = true) as
select
  p.id,
  p.email,
  p.display_name,
  p.created_at,
  (select count(*) from public.user_preferences up where up.user_id = p.id and up.status = 'active')::int
    as active_preferences,
  (select count(*) from public.orders o where o.user_id = p.id)::int as orders_count,
  (select count(*) from public.ratings r where r.user_id = p.id)::int as ratings_count,
  (select count(*) from public.conversations c where c.user_id = p.id)::int as conversations_count,
  greatest(
    (select max(c.updated_at) from public.conversations c where c.user_id = p.id),
    (select max(o.created_at) from public.orders o where o.user_id = p.id),
    (select max(r.updated_at) from public.ratings r where r.user_id = p.id),
    (select max(up.updated_at) from public.user_preferences up where up.user_id = p.id)
  ) as last_active_at
from public.profiles p;

revoke all on public.rated_items from anon, authenticated;
revoke all on public.taste_affinity from anon, authenticated;
revoke all on public.conversation_overview from anon, authenticated;
revoke all on public.user_overview from anon, authenticated;
grant select on public.rated_items to authenticated, service_role;
grant select on public.taste_affinity to authenticated, service_role;
grant select on public.conversation_overview to authenticated, service_role;
grant select on public.user_overview to authenticated, service_role;
