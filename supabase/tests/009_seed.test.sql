-- Seed sanity: menus are big and varied enough, menu data is consistent, demo users and personas exist.
begin;
create extension if not exists pgtap with schema extensions;
select plan(22);

select is((select count(*)::int from public.restaurants), 10, '10 restaurants');
select is((select count(*)::int from public.restaurants r
  where (select count(*) from public.menu_items m where m.restaurant_id = r.id) < 12), 0,
  'every restaurant has at least 12 items');
select is((select count(*)::int from public.restaurants r
  where (select count(distinct category) from public.menu_items m where m.restaurant_id = r.id) < 3), 0,
  'every restaurant has at least 3 categories');
select is((select count(*)::int from public.restaurants r
  where not exists (select 1 from public.menu_items m where m.restaurant_id = r.id and m.category = 'drink')
     or not exists (select 1 from public.menu_items m where m.restaurant_id = r.id and m.category in ('dessert', 'side'))), 0,
  'every restaurant has a drink and a dessert or side');
select is((select count(*)::int from public.restaurants r
  where not exists (select 1 from public.menu_items m where m.restaurant_id = r.id and m.is_vegetarian)
     or not exists (select 1 from public.menu_items m where m.restaurant_id = r.id and not m.is_vegetarian)), 0,
  'every restaurant has vegetarian and non-vegetarian items');
select ok((select count(distinct price) from public.menu_items) >= 30, 'prices vary');
select is((select array_agg(distinct spice_level order by spice_level) from public.menu_items), array[0, 1, 2, 3]::smallint[],
  'spice levels 0 to 3 are all used');
select is((select count(*)::int from public.menu_items where allergens is null), 0, 'every item has an allergens list');
select is((select count(*)::int from public.menu_items where cardinality(ingredients) = 0), 0, 'every item lists ingredients');
select is((select count(*)::int from public.menu_items where name_ar = '' or name_ar ~ '[A-Za-z]'), 0,
  'every item has an Arabic name');
select is((select count(*)::int from public.menu_items where is_vegan and allergens && array['dairy', 'egg', 'fish', 'shellfish']), 0,
  'vegan items carry no animal allergens');
select is((select count(*)::int from public.menu_items
  where (ingredients && array['butter', 'cream', 'yogurt', 'milk', 'paneer', 'ghee', 'parmesan', 'mozzarella', 'halloumi', 'cheddar'])
    and not 'dairy' = any (allergens)), 0, 'dairy ingredients imply the dairy allergen');
select is((select count(*)::int from public.menu_items
  where (ingredients && array['wheat flour', 'pita bread', 'penne pasta', 'bulgur', 'kataifi pastry', 'soy sauce'])
    and not 'gluten' = any (allergens)), 0, 'wheat ingredients imply the gluten allergen');
select is((select count(*)::int from public.menu_items
  where (ingredients && array['roasted peanut', 'peanut sauce']) <> ('peanut' = any (allergens))), 0,
  'peanut allergen matches peanut ingredients');
select is((select count(*)::int from public.menu_items
  where (ingredients && array['salmon', 'tuna', 'anchovy']) <> ('fish' = any (allergens))), 0,
  'fish allergen matches fish ingredients');
select is(
  (select array_agg(m.slug) from public.menu_items m join public.restaurants r on r.id = m.restaurant_id
   where r.slug = 'bella-napoli' and 'fish' = any (m.allergens) and not 'gluten' = any (m.allergens)),
  array['grilled-salmon'], 'grilled-salmon is the only gluten-free fish dish at Bella Napoli');
select is(
  (select array_agg(m.slug) from public.menu_items m join public.restaurants r on r.id = m.restaurant_id
   where r.slug = 'spice-route' and m.is_vegetarian and m.category = 'main' and 'chickpea' = any (m.tags)),
  array['chana-masala'], 'chana-masala is the only vegetarian chickpea main at Spice Route');

select is((select count(*)::int from auth.users u join public.profiles p on p.id = u.id
  where u.email like '%@foodies.demo'), 8, '8 demo users with profiles');
select is((select count(*)::int from auth.identities where provider = 'email' and user_id::text like '00000000-0000-4000-a000-%'), 8,
  'every demo user has an email identity');
select is((select raw_app_meta_data ->> 'role' from auth.users where email = 'admin@foodies.demo'), 'platform_admin',
  'the admin carries the platform_admin role');
select results_eq($$select email, active_preferences, orders_count, ratings_count, conversations_count
  from public.user_overview where email like '%@foodies.demo' order by email$$,
  $$values ('admin@foodies.demo', 0, 0, 0, 0), ('faisal@foodies.demo', 4, 2, 6, 1), ('hana@foodies.demo', 0, 0, 0, 0),
           ('layla@foodies.demo', 3, 2, 5, 1), ('noura@foodies.demo', 5, 2, 5, 1), ('omar@foodies.demo', 4, 2, 5, 1),
           ('reem@foodies.demo', 3, 3, 6, 1), ('yousef@foodies.demo', 0, 0, 0, 0)$$,
  'persona history matches the script; empty users are empty');
select is((select count(*)::int from public.user_preferences where status = 'superseded'), 3,
  'Layla, Omar and Faisal each have one superseded preference');

select * from finish();
rollback;
