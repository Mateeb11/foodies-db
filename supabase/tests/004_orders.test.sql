-- Orders: draft with name/price snapshot and total, item validation, confirm/cancel rules, isolation.
begin;
create extension if not exists pgtap with schema extensions;
select plan(17);

insert into auth.users (id, email) values
  ('00000004-0000-4000-a000-00000000000a', 'a4@test.local'),
  ('00000004-0000-4000-a000-00000000000b', 'b4@test.local');

select set_config('test.restaurant', (select id::text from public.restaurants where slug = 'spice-route'), true);
select set_config('test.chicken', (select m.id::text from public.menu_items m join public.restaurants r on r.id = m.restaurant_id
  where r.slug = 'spice-route' and m.slug = 'butter-chicken'), true);
select set_config('test.naan', (select m.id::text from public.menu_items m join public.restaurants r on r.id = m.restaurant_id
  where r.slug = 'spice-route' and m.slug = 'garlic-naan'), true);
select set_config('test.elsewhere', (select m.id::text from public.menu_items m join public.restaurants r on r.id = m.restaurant_id
  where r.slug = 'tandoor-house' and m.slug = 'murgh-makhani'), true);

-- user A
select set_config('request.jwt.claims', '{"sub": "00000004-0000-4000-a000-00000000000a", "role": "authenticated", "app_metadata": {}}', true);
set local role authenticated;

select set_config('test.order', (select id::text from public.create_draft_order(
  current_setting('test.restaurant')::uuid,
  jsonb_build_array(
    jsonb_build_object('menu_item_id', current_setting('test.chicken'), 'quantity', 2, 'note', 'extra gravy'),
    jsonb_build_object('menu_item_id', current_setting('test.naan'))))), true);

select is((select status from public.orders where id = current_setting('test.order')::uuid), 'draft', 'order starts as draft');
select is((select total from public.orders where id = current_setting('test.order')::uuid), 116.00::numeric,
  'total = 2 x 52 + 12');
select results_eq(
  $$select name, unit_price, quantity::int, note from public.order_items
    where order_id = current_setting('test.order')::uuid order by unit_price desc$$,
  $$values ('Butter Chicken', 52.00::numeric, 2, 'extra gravy'), ('Garlic Naan', 12.00::numeric, 1, null)$$,
  'lines snapshot name, price, quantity and note');

select throws_ok(
  format('select public.create_draft_order(%L, %L)', current_setting('test.restaurant'),
    jsonb_build_array(jsonb_build_object('menu_item_id', current_setting('test.elsewhere')))),
  '22023', null, 'an item from another restaurant is refused');
select throws_ok(
  format('select public.create_draft_order(%L, %L)', current_setting('test.restaurant'), '[]'),
  '22023', null, 'an empty order is refused');
select throws_ok(
  format('select public.create_draft_order(%L, %L)', current_setting('test.restaurant'),
    jsonb_build_array(jsonb_build_object('menu_item_id', current_setting('test.naan'), 'quantity', 21))),
  '22023', null, 'quantity above 20 is refused');
select throws_ok($$insert into public.orders (user_id, restaurant_id, total)
  values ('00000004-0000-4000-a000-00000000000a', current_setting('test.restaurant')::uuid, 1)$$,
  '42501', null, 'no direct inserts into orders');
select throws_ok($$update public.order_items set unit_price = 1$$, '42501', null, 'no direct updates of order lines');

-- snapshot survives a menu price change
reset role;
update public.menu_items set price = 99, name = 'Renamed' where id = current_setting('test.chicken')::uuid;
set local role authenticated;
select is((select unit_price from public.order_items where menu_item_id = current_setting('test.chicken')::uuid
  and order_id = current_setting('test.order')::uuid), 52.00::numeric, 'price snapshot is unaffected by menu changes');

-- confirm is idempotent
select is((select status from public.confirm_order(current_setting('test.order')::uuid)), 'confirmed', 'confirm a draft');
select set_config('test.confirmed_at', (select confirmed_at::text from public.orders where id = current_setting('test.order')::uuid), true);
select is((select confirmed_at::text from public.confirm_order(current_setting('test.order')::uuid)),
  current_setting('test.confirmed_at'), 'confirming again changes nothing');
select throws_ok($$select public.cancel_order(current_setting('test.order')::uuid)$$, '22023', null,
  'a confirmed order cannot be cancelled');

-- cancel rules
select set_config('test.order2', (select id::text from public.create_draft_order(
  current_setting('test.restaurant')::uuid,
  jsonb_build_array(jsonb_build_object('menu_item_id', current_setting('test.naan'))))), true);
select is((select status from public.cancel_order(current_setting('test.order2')::uuid)), 'cancelled', 'cancel a draft');
select throws_ok($$select public.confirm_order(current_setting('test.order2')::uuid)$$, '22023', null,
  'a cancelled order cannot be confirmed');

-- user B
select set_config('request.jwt.claims', '{"sub": "00000004-0000-4000-a000-00000000000b", "role": "authenticated", "app_metadata": {}}', true);
select is((select count(*)::int from public.orders where user_id = '00000004-0000-4000-a000-00000000000a'), 0,
  'another user cannot read A''s orders');
select is((select count(*)::int from public.order_items where order_id = current_setting('test.order')::uuid), 0,
  'another user cannot read A''s order lines');
select throws_ok($$select public.confirm_order(current_setting('test.order2')::uuid)$$, 'P0002', null,
  'another user cannot touch A''s order');
reset role;

select * from finish();
rollback;
