-- Write RPCs for memory and orders. They run as definer so the supersede / snapshot / validation rules
-- cannot be bypassed from a client. Error codes: 42501 not allowed, P0002 not found, 22023 invalid input/state.

create or replace function public.remember_preference(
  p_kind text,
  p_subject text,
  p_strength smallint default 1,
  p_value text default null,
  p_source text default 'stated',
  p_evidence text default null,
  p_conversation_id uuid default null
)
returns public.user_preferences
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_subject text := lower(trim(p_subject));
  v_old public.user_preferences;
  v_new public.user_preferences;
begin
  if v_uid is null then
    raise exception 'Not signed in' using errcode = '42501';
  end if;
  if p_kind is null or p_kind not in ('allergy', 'diet', 'like', 'dislike', 'budget', 'spice', 'cuisine', 'other') then
    raise exception 'Invalid preference kind: %', p_kind using errcode = '22023';
  end if;
  if p_source is null or p_source not in ('stated', 'inferred') then
    raise exception 'Invalid preference source: %', p_source using errcode = '22023';
  end if;
  if p_strength is null or p_strength not between -2 and 2 then
    raise exception 'Strength must be between -2 and 2' using errcode = '22023';
  end if;
  if coalesce(v_subject, '') = '' then
    raise exception 'Subject is required' using errcode = '22023';
  end if;
  if p_conversation_id is not null and not exists (
    select 1 from public.conversations where id = p_conversation_id and user_id = v_uid
  ) then
    raise exception 'Conversation not found' using errcode = 'P0002';
  end if;

  select * into v_old
  from public.user_preferences
  where user_id = v_uid and kind = p_kind and subject = v_subject and status = 'active'
  for update;

  if found then
    if v_old.value is not distinct from p_value and v_old.strength = p_strength then
      return v_old;  -- identical: nothing to remember
    end if;
    update public.user_preferences set status = 'superseded' where id = v_old.id;
  end if;

  insert into public.user_preferences (user_id, kind, subject, value, strength, source, evidence, conversation_id)
  values (v_uid, p_kind, v_subject, p_value, p_strength, p_source, p_evidence, p_conversation_id)
  returning * into v_new;

  if v_old.id is not null then
    update public.user_preferences set superseded_by = v_new.id where id = v_old.id;
  end if;

  return v_new;
end;
$$;

create or replace function public.retract_preference(p_id uuid)
returns public.user_preferences
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.user_preferences;
begin
  if auth.uid() is null then
    raise exception 'Not signed in' using errcode = '42501';
  end if;
  update public.user_preferences
  set status = 'retracted'
  where id = p_id and user_id = auth.uid() and status = 'active'
  returning * into v_row;
  if not found then
    raise exception 'Preference not found' using errcode = 'P0002';
  end if;
  return v_row;
end;
$$;

-- p_items = [{"menu_item_id": uuid, "quantity": int, "note": text?}], 1..20 lines.
create or replace function public.create_draft_order(
  p_restaurant_id uuid,
  p_items jsonb,
  p_conversation_id uuid default null
)
returns public.orders
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_order public.orders;
  v_line jsonb;
  v_item public.menu_items;
  v_item_id uuid;
  v_qty int;
begin
  if v_uid is null then
    raise exception 'Not signed in' using errcode = '42501';
  end if;
  if not exists (select 1 from public.restaurants where id = p_restaurant_id and is_active) then
    raise exception 'Restaurant not found' using errcode = 'P0002';
  end if;
  if p_items is null or jsonb_typeof(p_items) <> 'array'
     or jsonb_array_length(p_items) not between 1 and 20 then
    raise exception 'An order needs 1 to 20 lines' using errcode = '22023';
  end if;
  if p_conversation_id is not null and not exists (
    select 1 from public.conversations where id = p_conversation_id and user_id = v_uid
  ) then
    raise exception 'Conversation not found' using errcode = 'P0002';
  end if;

  insert into public.orders (user_id, restaurant_id, conversation_id, total)
  values (v_uid, p_restaurant_id, p_conversation_id, 0)
  returning * into v_order;

  for v_line in select * from jsonb_array_elements(p_items) loop
    if coalesce(v_line ->> 'menu_item_id', '') !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
      raise exception 'Invalid menu_item_id' using errcode = '22023';
    end if;
    v_item_id := (v_line ->> 'menu_item_id')::uuid;
    if coalesce(v_line ->> 'quantity', '1') !~ '^[0-9]{1,2}$' then
      raise exception 'Quantity must be between 1 and 20' using errcode = '22023';
    end if;
    v_qty := coalesce((v_line ->> 'quantity')::int, 1);
    if v_qty not between 1 and 20 then
      raise exception 'Quantity must be between 1 and 20' using errcode = '22023';
    end if;

    select * into v_item from public.menu_items
    where id = v_item_id and restaurant_id = p_restaurant_id and is_available;
    if not found then
      raise exception 'Item % is not available at this restaurant', v_item_id using errcode = '22023';
    end if;

    insert into public.order_items (order_id, menu_item_id, name, unit_price, quantity, note)
    values (v_order.id, v_item.id, v_item.name, v_item.price, v_qty, nullif(trim(v_line ->> 'note'), ''));
  end loop;

  update public.orders
  set total = (select sum(line_total) from public.order_items where order_id = v_order.id)
  where id = v_order.id
  returning * into v_order;

  return v_order;
end;
$$;

create or replace function public.confirm_order(p_order_id uuid)
returns public.orders
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_order public.orders;
begin
  if auth.uid() is null then
    raise exception 'Not signed in' using errcode = '42501';
  end if;
  select * into v_order from public.orders where id = p_order_id and user_id = auth.uid() for update;
  if not found then
    raise exception 'Order not found' using errcode = 'P0002';
  end if;
  if v_order.status = 'confirmed' then
    return v_order;  -- idempotent
  end if;
  if v_order.status = 'cancelled' then
    raise exception 'Order is cancelled' using errcode = '22023';
  end if;
  update public.orders set status = 'confirmed', confirmed_at = now()
  where id = p_order_id
  returning * into v_order;
  return v_order;
end;
$$;

create or replace function public.cancel_order(p_order_id uuid)
returns public.orders
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_order public.orders;
begin
  if auth.uid() is null then
    raise exception 'Not signed in' using errcode = '42501';
  end if;
  select * into v_order from public.orders where id = p_order_id and user_id = auth.uid() for update;
  if not found then
    raise exception 'Order not found' using errcode = 'P0002';
  end if;
  if v_order.status <> 'draft' then
    raise exception 'Only draft orders can be cancelled' using errcode = '22023';
  end if;
  update public.orders set status = 'cancelled' where id = p_order_id
  returning * into v_order;
  return v_order;
end;
$$;

create or replace function public.rate_order_item(
  p_order_item_id uuid,
  p_stars smallint,
  p_comment text default null
)
returns public.ratings
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_menu_item_id uuid;
  v_confirmed_at timestamptz;
  v_rating public.ratings;
begin
  if v_uid is null then
    raise exception 'Not signed in' using errcode = '42501';
  end if;
  if p_stars is null or p_stars not between 1 and 5 then
    raise exception 'Stars must be between 1 and 5' using errcode = '22023';
  end if;

  select oi.menu_item_id, o.confirmed_at into v_menu_item_id, v_confirmed_at
  from public.order_items oi
  join public.orders o on o.id = oi.order_id
  where oi.id = p_order_item_id and o.user_id = v_uid;
  if not found then
    raise exception 'Order line not found' using errcode = 'P0002';
  end if;
  if not internal.order_is_served(v_confirmed_at) then
    raise exception 'Order not served yet' using errcode = '22023';
  end if;

  insert into public.ratings (user_id, order_item_id, menu_item_id, stars, comment)
  values (v_uid, p_order_item_id, v_menu_item_id, p_stars, p_comment)
  on conflict (order_item_id) do update
    set stars = excluded.stars, comment = excluded.comment
  returning * into v_rating;
  return v_rating;
end;
$$;

revoke execute on function public.remember_preference(text, text, smallint, text, text, text, uuid) from public, anon;
revoke execute on function public.retract_preference(uuid) from public, anon;
revoke execute on function public.create_draft_order(uuid, jsonb, uuid) from public, anon;
revoke execute on function public.confirm_order(uuid) from public, anon;
revoke execute on function public.cancel_order(uuid) from public, anon;
revoke execute on function public.rate_order_item(uuid, smallint, text) from public, anon;

grant execute on function public.remember_preference(text, text, smallint, text, text, text, uuid) to authenticated, service_role;
grant execute on function public.retract_preference(uuid) to authenticated, service_role;
grant execute on function public.create_draft_order(uuid, jsonb, uuid) to authenticated, service_role;
grant execute on function public.confirm_order(uuid) to authenticated, service_role;
grant execute on function public.cancel_order(uuid) to authenticated, service_role;
grant execute on function public.rate_order_item(uuid, smallint, text) to authenticated, service_role;
