-- taste_affinity: ratings, unrated order lines and stated likes produce the expected sign and ranking.
begin;
create extension if not exists pgtap with schema extensions;
select plan(12);

insert into auth.users (id, email) values
  ('00000006-0000-4000-a000-00000000000a', 'a6@test.local'),
  ('00000006-0000-4000-a000-00000000000b', 'b6@test.local');

-- Two confirmed orders at spice-route: one yesterday, one 90 days ago.
insert into public.orders (id, user_id, restaurant_id, status, total, created_at, confirmed_at)
select v.id::uuid, '00000006-0000-4000-a000-00000000000a', r.id, 'confirmed', 1, v.at, v.at
from public.restaurants r,
  (values ('00000006-0000-4000-b000-000000000001', now() - interval '1 day'),
          ('00000006-0000-4000-b000-000000000002', now() - interval '90 days')) as v (id, at)
where r.slug = 'spice-route';

insert into public.order_items (id, order_id, menu_item_id, name, unit_price, quantity)
select v.id::uuid, v.order_id::uuid, m.id, m.name, m.price, 1
from (values
  ('00000006-0000-4000-e000-000000000001', '00000006-0000-4000-b000-000000000001', 'butter-chicken'),
  ('00000006-0000-4000-e000-000000000002', '00000006-0000-4000-b000-000000000001', 'lamb-vindaloo'),
  ('00000006-0000-4000-e000-000000000003', '00000006-0000-4000-b000-000000000001', 'masala-chai'),
  ('00000006-0000-4000-e000-000000000004', '00000006-0000-4000-b000-000000000002', 'tandoori-chicken')
) as v (id, order_id, slug)
join public.menu_items m on m.slug = v.slug
join public.restaurants r on r.id = m.restaurant_id and r.slug = 'spice-route';

-- Ratings: butter chicken 5 (recent), vindaloo 1 (recent), tandoori chicken 5 (90 days old). Chai unrated.
insert into public.ratings (user_id, order_item_id, menu_item_id, stars, created_at)
select '00000006-0000-4000-a000-00000000000a', oi.id, oi.menu_item_id, v.stars, v.at
from (values
  ('00000006-0000-4000-e000-000000000001', 5, now() - interval '1 day'),
  ('00000006-0000-4000-e000-000000000002', 1, now() - interval '1 day'),
  ('00000006-0000-4000-e000-000000000004', 5, now() - interval '90 days')
) as v (id, stars, at)
join public.order_items oi on oi.id = v.id::uuid;

insert into public.user_preferences (user_id, kind, subject, strength, status) values
  ('00000006-0000-4000-a000-00000000000a', 'like', 'pistachio', 2, 'active'),
  ('00000006-0000-4000-a000-00000000000a', 'dislike', 'mushroom', -2, 'active'),
  ('00000006-0000-4000-a000-00000000000a', 'cuisine', 'japanese', 1, 'active'),
  ('00000006-0000-4000-a000-00000000000a', 'like', 'truffle', 2, 'superseded'),
  ('00000006-0000-4000-a000-00000000000a', 'allergy', 'peanut', -2, 'active');

select set_config('request.jwt.claims', '{"sub": "00000006-0000-4000-a000-00000000000a", "role": "authenticated", "app_metadata": {}}', true);
set local role authenticated;

create temp view a as select attribute_type, attribute_value, score from public.taste_affinity;

select ok((select score from a where attribute_type = 'dish_family' and attribute_value = 'butter_chicken') > 0.95,
  'a recent 5-star rating gives a score close to +1');
select ok((select score from a where attribute_type = 'dish_family' and attribute_value = 'vindaloo') < -0.95,
  'a recent 1-star rating gives a score close to -1');
select ok((select score from a where attribute_type = 'dish_family' and attribute_value = 'masala_chai') between 0.24 and 0.25,
  'an unrated confirmed order line counts +0.25 (decayed)');
select ok(
  (select score from a where attribute_type = 'dish_family' and attribute_value = 'tandoori_chicken')
  < (select score from a where attribute_type = 'dish_family' and attribute_value = 'butter_chicken'),
  'older ratings weigh less than recent ones');
select ok(
  (select score from a where attribute_type = 'dish_family' and attribute_value = 'masala_chai')
  < (select score from a where attribute_type = 'dish_family' and attribute_value = 'butter_chicken'),
  'a rated favourite ranks above a merely ordered item');
select is((select score from a where attribute_type = 'term' and attribute_value = 'pistachio'), 1.000::numeric(6,3),
  'a stated like (+2) gives term score +1');
select is((select score from a where attribute_type = 'term' and attribute_value = 'mushroom'), -1.000::numeric(6,3),
  'a stated dislike (-2) gives term score -1');
select is((select score from a where attribute_type = 'cuisine' and attribute_value = 'japanese'), 0.500::numeric(6,3),
  'a cuisine preference feeds the cuisine affinity');
select is((select count(*)::int from a where attribute_value in ('truffle', 'peanut')), 0,
  'superseded preferences and constraints (allergy) are not affinities');
select ok((select score from a where attribute_type = 'cuisine' and attribute_value = 'indian') > 0,
  'ratings also roll up to cuisine');
select is((select count(*)::int from a where attribute_type = 'spice' and attribute_value = '0'), 0,
  'drinks (masala chai, spice 0) do not feed the spice affinity');

select set_config('request.jwt.claims', '{"sub": "00000006-0000-4000-a000-00000000000b", "role": "authenticated", "app_metadata": {}}', true);
select is((select count(*)::int from public.taste_affinity where user_id = '00000006-0000-4000-a000-00000000000a'), 0,
  'another user cannot read A''s taste profile');
reset role;

select * from finish();
rollback;
