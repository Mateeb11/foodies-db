-- Ratings: only own lines of served orders, upsert per line.
begin;
create extension if not exists pgtap with schema extensions;
select plan(8);

insert into auth.users (id, email) values
  ('00000005-0000-4000-a000-00000000000a', 'a5@test.local'),
  ('00000005-0000-4000-a000-00000000000b', 'b5@test.local');

select set_config('test.restaurant', (select id::text from public.restaurants where slug = 'smash-lab'), true);
select set_config('test.item', (select m.id::text from public.menu_items m join public.restaurants r on r.id = m.restaurant_id
  where r.slug = 'smash-lab' and m.slug = 'classic-smash'), true);

select set_config('request.jwt.claims', '{"sub": "00000005-0000-4000-a000-00000000000a", "role": "authenticated", "app_metadata": {}}', true);
set local role authenticated;
select set_config('test.order', (select id::text from public.create_draft_order(
  current_setting('test.restaurant')::uuid,
  jsonb_build_array(jsonb_build_object('menu_item_id', current_setting('test.item'))))), true);
select set_config('test.line', (select id::text from public.order_items where order_id = current_setting('test.order')::uuid), true);

select throws_ok($$select public.rate_order_item(current_setting('test.line')::uuid, 5::smallint)$$,
  '22023', 'Order not served yet', 'a draft order cannot be rated');
select public.confirm_order(current_setting('test.order')::uuid);
select throws_ok($$select public.rate_order_item(current_setting('test.line')::uuid, 5::smallint)$$,
  '22023', 'Order not served yet', 'a just-confirmed order cannot be rated yet');

-- move confirmation 1 minute into the past: now it is served
reset role;
update public.orders set confirmed_at = now() - interval '1 minute' where id = current_setting('test.order')::uuid;
set local role authenticated;

select is((select stars::int from public.rate_order_item(current_setting('test.line')::uuid, 4::smallint, 'Good')), 4,
  'a served line can be rated');
select is((select stars::int from public.rate_order_item(current_setting('test.line')::uuid, 5::smallint, 'Great')), 5,
  'rating again updates the same row');
select is((select count(*)::int from public.ratings where order_item_id = current_setting('test.line')::uuid), 1,
  'still one rating per line');
select throws_ok($$select public.rate_order_item(current_setting('test.line')::uuid, 6::smallint)$$,
  '22023', null, 'stars must be 1..5');

select set_config('request.jwt.claims', '{"sub": "00000005-0000-4000-a000-00000000000b", "role": "authenticated", "app_metadata": {}}', true);
select throws_ok($$select public.rate_order_item(current_setting('test.line')::uuid, 1::smallint)$$,
  'P0002', null, 'another user cannot rate A''s line');
select is((select count(*)::int from public.ratings where user_id = '00000005-0000-4000-a000-00000000000a'), 0,
  'another user cannot read A''s ratings');
reset role;

select * from finish();
rollback;
