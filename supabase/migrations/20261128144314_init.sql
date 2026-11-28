SET local check_function_bodies = off;

CREATE SCHEMA "adk";

CREATE SCHEMA "internal";

CREATE TABLE "public"."agent_settings" (
  "id"               smallint                 NOT NULL DEFAULT 1,
  "provider"         text                     NOT NULL DEFAULT 'openrouter'::text,
  "model"            text                     NOT NULL DEFAULT 'google/gemini-3.8-flash'::text,
  "reasoning_effort" text                     DEFAULT 'low'::text,
  "thinking_enabled" boolean                  NOT NULL DEFAULT false,
  "thinking_budget"  integer,
  "genui_enabled"    boolean                  NOT NULL DEFAULT true,
  "persona_prompt"   text                     NOT NULL,
  "updated_at"       timestamp with time zone NOT NULL DEFAULT now(),
  "updated_by"       uuid,
  CONSTRAINT "agent_settings_id_check" CHECK ((id = 1)),
  CONSTRAINT "agent_settings_pkey" PRIMARY KEY (id),
  CONSTRAINT "agent_settings_provider_check" CHECK ((provider = ANY (ARRAY['openrouter'::text, 'gemini'::text, 'openai'::text, 'anthropic'::text]))),
  CONSTRAINT "agent_settings_reasoning_effort_check" CHECK ((reasoning_effort = ANY (ARRAY['low'::text, 'medium'::text, 'high'::text]))),
  CONSTRAINT "agent_settings_thinking_budget_check" CHECK (((thinking_budget IS NULL) OR ((thinking_budget >= 128) AND (thinking_budget <= 32768))))
);

ALTER TABLE "public"."agent_settings"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."agent_settings" FROM "anon";

CREATE TABLE "public"."conversations" (
  "id"                    uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "title"                 text                     NOT NULL DEFAULT 'New chat'::text,
  "current_restaurant_id" uuid,
  "created_at"            timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at"            timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "conversations_pkey" PRIMARY KEY (id),
  "user_id"               uuid                     NOT NULL DEFAULT auth.uid()
);

ALTER TABLE "public"."conversations"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."conversations" FROM "anon";

CREATE TABLE "public"."menu_items" (
  "id"            uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "restaurant_id" uuid                     NOT NULL,
  "slug"          text                     NOT NULL,
  "name"          text                     NOT NULL,
  "name_ar"       text                     NOT NULL,
  "description"   text                     NOT NULL,
  "category"      text                     NOT NULL,
  "price"         numeric(8,2)             NOT NULL,
  "is_vegetarian" boolean                  NOT NULL,
  "is_vegan"      boolean                  NOT NULL DEFAULT false,
  "spice_level"   smallint                 NOT NULL DEFAULT 0,
  "ingredients"   text[]                   NOT NULL,
  "allergens"     text[]                   NOT NULL DEFAULT '{}'::text[],
  "dish_family"   text                     NOT NULL,
  "tags"          text[]                   NOT NULL DEFAULT '{}'::text[],
  "is_available"  boolean                  NOT NULL DEFAULT true,
  "created_at"    timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "menu_items_allergens_check"
    CHECK
    ((allergens <@ ARRAY['gluten'::text, 'dairy'::text, 'egg'::text, 'peanut'::text, 'tree_nut'::text, 'sesame'::text, 'soy'::text, 'fish'::text, 'shellfish'::text,
    'mustard'::text])),
  CONSTRAINT "menu_items_category_check" CHECK ((category = ANY (ARRAY['starter'::text, 'main'::text, 'side'::text, 'drink'::text, 'dessert'::text]))),
  CONSTRAINT "menu_items_check" CHECK (((NOT is_vegan) OR is_vegetarian)),
  CONSTRAINT "menu_items_pkey" PRIMARY KEY (id),
  CONSTRAINT "menu_items_price_check" CHECK ((price > (0)::numeric)),
  CONSTRAINT "menu_items_restaurant_id_slug_key" UNIQUE (restaurant_id, slug),
  CONSTRAINT "menu_items_spice_level_check" CHECK (((spice_level >= 0) AND (spice_level <= 3)))
);

ALTER TABLE "public"."menu_items"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."menu_items" FROM "anon";

CREATE TABLE "public"."message_feedback" (
  "id"         uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "message_id" uuid                     NOT NULL,
  "helpful"    boolean                  NOT NULL,
  "comment"    text,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at" timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "message_feedback_message_id_key" UNIQUE (message_id),
  CONSTRAINT "message_feedback_pkey" PRIMARY KEY (id),
  "user_id"    uuid                     NOT NULL DEFAULT auth.uid()
);

ALTER TABLE "public"."message_feedback"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."message_feedback" FROM "anon";

CREATE TABLE "public"."messages" (
  "id"              uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "conversation_id" uuid                     NOT NULL,
  "role"            text                     NOT NULL,
  "content"         text                     NOT NULL,
  "tool_calls"      jsonb,
  "created_at"      timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "messages_pkey" PRIMARY KEY (id),
  CONSTRAINT "messages_role_check" CHECK ((role = ANY (ARRAY['user'::text, 'assistant'::text]))),
  "user_id"         uuid                     NOT NULL DEFAULT auth.uid()
);

ALTER TABLE "public"."messages"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."messages" FROM "anon";

CREATE TABLE "public"."order_items" (
  "id"           uuid         NOT NULL DEFAULT gen_random_uuid(),
  "order_id"     uuid         NOT NULL,
  "menu_item_id" uuid         NOT NULL,
  "name"         text         NOT NULL,
  "unit_price"   numeric(8,2) NOT NULL,
  "quantity"     smallint     NOT NULL,
  "note"         text,
  CONSTRAINT "order_items_pkey" PRIMARY KEY (id),
  CONSTRAINT "order_items_quantity_check" CHECK (((quantity >= 1) AND (quantity <= 20)))
);

ALTER TABLE "public"."order_items"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."order_items" FROM "anon";

CREATE TABLE "public"."orders" (
  "id"              uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "user_id"         uuid                     NOT NULL,
  "restaurant_id"   uuid                     NOT NULL,
  "conversation_id" uuid,
  "status"          text                     NOT NULL DEFAULT 'draft'::text,
  "total"           numeric(8,2)             NOT NULL,
  "created_at"      timestamp with time zone NOT NULL DEFAULT now(),
  "confirmed_at"    timestamp with time zone,
  CONSTRAINT "orders_check" CHECK (((status = 'confirmed'::text) = (confirmed_at IS NOT NULL))),
  CONSTRAINT "orders_pkey" PRIMARY KEY (id),
  CONSTRAINT "orders_status_check" CHECK ((status = ANY (ARRAY['draft'::text, 'confirmed'::text, 'cancelled'::text])))
);

ALTER TABLE "public"."orders"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."orders" FROM "anon";

CREATE TABLE "public"."profiles" (
  "id"           uuid                     NOT NULL,
  "email"        text                     NOT NULL,
  "display_name" text                     NOT NULL,
  "locale"       text                     NOT NULL DEFAULT 'en'::text,
  "created_at"   timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at"   timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "profiles_locale_check" CHECK ((locale = ANY (ARRAY['en'::text, 'ar'::text]))),
  CONSTRAINT "profiles_pkey" PRIMARY KEY (id)
);

ALTER TABLE "public"."profiles"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."profiles" FROM "anon";

CREATE TABLE "public"."ratings" (
  "id"            uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "user_id"       uuid                     NOT NULL,
  "order_item_id" uuid                     NOT NULL,
  "menu_item_id"  uuid                     NOT NULL,
  "stars"         smallint                 NOT NULL,
  "comment"       text,
  "created_at"    timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at"    timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "ratings_order_item_id_key" UNIQUE (order_item_id),
  CONSTRAINT "ratings_pkey" PRIMARY KEY (id),
  CONSTRAINT "ratings_stars_check" CHECK (((stars >= 1) AND (stars <= 5)))
);

ALTER TABLE "public"."ratings"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."ratings" FROM "anon";

CREATE TABLE "public"."restaurants" (
  "id"          uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "slug"        text                     NOT NULL,
  "name"        text                     NOT NULL,
  "name_ar"     text                     NOT NULL,
  "cuisine"     text                     NOT NULL,
  "description" text                     NOT NULL,
  "district"    text                     NOT NULL,
  "lat"         double precision         NOT NULL,
  "lng"         double precision         NOT NULL,
  "geofence_m"  integer                  NOT NULL DEFAULT 150,
  "is_active"   boolean                  NOT NULL DEFAULT true,
  "created_at"  timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "restaurants_cuisine_check"
    CHECK ((cuisine = ANY (ARRAY['indian'::text, 'burger'::text, 'italian'::text, 'saudi'::text, 'lebanese'::text, 'japanese'::text, 'healthy'::text, 'cafe'::text]))),
  CONSTRAINT "restaurants_geofence_m_check" CHECK (((geofence_m >= 25) AND (geofence_m <= 1000))),
  CONSTRAINT "restaurants_pkey" PRIMARY KEY (id),
  CONSTRAINT "restaurants_slug_key" UNIQUE (slug)
);

ALTER TABLE "public"."restaurants"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."restaurants" FROM "anon";

CREATE TABLE "public"."user_preferences" (
  "id"              uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "user_id"         uuid                     NOT NULL,
  "kind"            text                     NOT NULL,
  "subject"         text                     NOT NULL,
  "value"           text,
  "strength"        smallint                 NOT NULL DEFAULT 1,
  "status"          text                     NOT NULL DEFAULT 'active'::text,
  "superseded_by"   uuid,
  "source"          text                     NOT NULL DEFAULT 'stated'::text,
  "evidence"        text,
  "conversation_id" uuid,
  "created_at"      timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at"      timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "user_preferences_kind_check"
    CHECK ((kind = ANY (ARRAY['allergy'::text, 'diet'::text, 'like'::text, 'dislike'::text, 'budget'::text, 'spice'::text, 'cuisine'::text, 'other'::text]))),
  CONSTRAINT "user_preferences_pkey" PRIMARY KEY (id),
  CONSTRAINT "user_preferences_source_check" CHECK ((source = ANY (ARRAY['stated'::text, 'inferred'::text]))),
  CONSTRAINT "user_preferences_status_check" CHECK ((status = ANY (ARRAY['active'::text, 'superseded'::text, 'retracted'::text]))),
  CONSTRAINT "user_preferences_strength_check" CHECK (((strength >= '-2'::integer) AND (strength <= 2)))
);

ALTER TABLE "public"."user_preferences"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."user_preferences" FROM "anon";

CREATE TABLE "public"."user_summaries" (
  "user_id"      uuid                     NOT NULL,
  "summary"      text                     NOT NULL,
  "model"        text                     NOT NULL,
  "generated_at" timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "user_summaries_pkey" PRIMARY KEY (user_id)
);

ALTER TABLE "public"."user_summaries"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."user_summaries" FROM "anon";

ALTER TABLE "public"."order_items"
  ADD COLUMN "line_total" numeric(8,2) GENERATED ALWAYS AS ((unit_price * (quantity)::numeric)) STORED;

CREATE OR REPLACE FUNCTION internal.bump_conversation()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
begin
  update public.conversations set updated_at = now() where id = new.conversation_id;
  return new;
end;
$function$;

CREATE OR REPLACE FUNCTION internal.handle_new_user()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
begin
  insert into public.profiles (id, email, display_name)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data ->> 'display_name', split_part(new.email, '@', 1))
  );
  return new;
end;
$function$;

CREATE OR REPLACE FUNCTION internal.is_admin()
  RETURNS boolean
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$
  select coalesce(auth.jwt() -> 'app_metadata' ->> 'role', '') = 'platform_admin'
$function$;

CREATE OR REPLACE FUNCTION internal.order_is_served (
  confirmed_at timestamp with time zone
)
  RETURNS boolean
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$
  select confirmed_at is not null and confirmed_at <= now() - interval '30 seconds'
$function$;

CREATE OR REPLACE FUNCTION internal.touch_updated_at()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  SET search_path TO ''
  AS $function$
begin
  new.updated_at = now();
  return new;
end;
$function$;

CREATE OR REPLACE FUNCTION public.cancel_order (
  p_order_id uuid
)
  RETURNS public.orders
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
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
$function$;

REVOKE ALL ON FUNCTION "public"."cancel_order"(uuid) FROM PUBLIC, "anon";

CREATE OR REPLACE FUNCTION public.confirm_order (
  p_order_id uuid
)
  RETURNS public.orders
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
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
$function$;

REVOKE ALL ON FUNCTION "public"."confirm_order"(uuid) FROM PUBLIC, "anon";

CREATE OR REPLACE FUNCTION public.create_draft_order (
  p_restaurant_id   uuid,
  p_items           jsonb,
  p_conversation_id uuid  DEFAULT NULL::uuid
)
  RETURNS public.orders
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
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
$function$;

REVOKE ALL ON FUNCTION "public"."create_draft_order"(uuid, jsonb, uuid) FROM PUBLIC, "anon";

CREATE OR REPLACE FUNCTION public.delete_provider_key (
  p_provider text
)
  RETURNS void
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
begin
  if auth.uid() is null or not internal.is_admin() then
    raise exception 'Admins only' using errcode = '42501';
  end if;
  if p_provider is null or p_provider not in ('gemini', 'openai', 'anthropic') then
    raise exception 'Invalid provider: %', p_provider using errcode = '22023';
  end if;
  delete from vault.secrets where name = 'provider_key_' || p_provider;
end;
$function$;

REVOKE ALL ON FUNCTION "public"."delete_provider_key"(text) FROM PUBLIC, "anon";

CREATE OR REPLACE FUNCTION public.get_provider_key (
  p_provider text
)
  RETURNS text
  LANGUAGE sql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
  select decrypted_secret from vault.decrypted_secrets where name = 'provider_key_' || p_provider limit 1
$function$;

REVOKE ALL ON FUNCTION "public"."get_provider_key"(text) FROM PUBLIC, "anon", "authenticated";

CREATE OR REPLACE FUNCTION public.provider_key_status()
  RETURNS TABLE (
    provider   text,
    has_key    boolean,
    updated_at timestamp with time zone
  )
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
begin
  if auth.uid() is null or not internal.is_admin() then
    raise exception 'Admins only' using errcode = '42501';
  end if;
  return query
  select p.provider, s.id is not null, s.updated_at
  from unnest(array['gemini', 'openai', 'anthropic']) with ordinality as p (provider, ord)
  left join vault.secrets s on s.name = 'provider_key_' || p.provider
  order by p.ord;
end;
$function$;

REVOKE ALL ON FUNCTION "public"."provider_key_status"() FROM PUBLIC, "anon";

CREATE OR REPLACE FUNCTION public.rate_order_item (
  p_order_item_id uuid,
  p_stars         smallint,
  p_comment       text     DEFAULT NULL::text
)
  RETURNS public.ratings
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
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
$function$;

REVOKE ALL ON FUNCTION "public"."rate_order_item"(uuid, smallint, text) FROM PUBLIC, "anon";

CREATE OR REPLACE FUNCTION public.remember_preference (
  p_kind            text,
  p_subject         text,
  p_strength        smallint DEFAULT 1,
  p_value           text     DEFAULT NULL::text,
  p_source          text     DEFAULT 'stated'::text,
  p_evidence        text     DEFAULT NULL::text,
  p_conversation_id uuid     DEFAULT NULL::uuid
)
  RETURNS public.user_preferences
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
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
$function$;

REVOKE ALL ON FUNCTION "public"."remember_preference"(text, text, smallint, text, text, text, uuid) FROM PUBLIC, "anon";

CREATE OR REPLACE FUNCTION public.retract_preference (
  p_id uuid
)
  RETURNS public.user_preferences
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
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
$function$;

REVOKE ALL ON FUNCTION "public"."retract_preference"(uuid) FROM PUBLIC, "anon";

CREATE OR REPLACE FUNCTION public.set_provider_key (
  p_provider text,
  p_api_key  text
)
  RETURNS void
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare
  v_id uuid;
begin
  if auth.uid() is null or not internal.is_admin() then
    raise exception 'Admins only' using errcode = '42501';
  end if;
  if p_provider is null or p_provider not in ('gemini', 'openai', 'anthropic') then
    raise exception 'Invalid provider: %', p_provider using errcode = '22023';
  end if;
  if coalesce(trim(p_api_key), '') = '' then
    raise exception 'API key is required' using errcode = '22023';
  end if;

  select id into v_id from vault.secrets where name = 'provider_key_' || p_provider;
  if v_id is null then
    perform vault.create_secret(trim(p_api_key), 'provider_key_' || p_provider, 'LLM provider API key');
  else
    perform vault.update_secret(v_id, trim(p_api_key));
  end if;
end;
$function$;

REVOKE ALL ON FUNCTION "public"."set_provider_key"(text, text) FROM PUBLIC, "anon";

ALTER TABLE "public"."messages"
  ADD CONSTRAINT "messages_conversation_id_fkey" FOREIGN KEY (conversation_id) REFERENCES public.conversations(id) ON DELETE CASCADE;

ALTER TABLE "public"."message_feedback"
  ADD CONSTRAINT "message_feedback_message_id_fkey" FOREIGN KEY (message_id) REFERENCES public.messages(id) ON DELETE CASCADE;

ALTER TABLE "public"."order_items"
  ADD CONSTRAINT "order_items_menu_item_id_fkey" FOREIGN KEY (menu_item_id) REFERENCES public.menu_items(id);

ALTER TABLE "public"."orders"
  ADD CONSTRAINT "orders_conversation_id_fkey" FOREIGN KEY (conversation_id) REFERENCES public.conversations(id) ON DELETE SET NULL;

ALTER TABLE "public"."order_items"
  ADD CONSTRAINT "order_items_order_id_fkey" FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;

ALTER TABLE "public"."profiles"
  ADD CONSTRAINT "profiles_id_fkey" FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."agent_settings"
  ADD CONSTRAINT "agent_settings_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES public.profiles(id) ON DELETE SET NULL;

ALTER TABLE "public"."orders"
  ADD CONSTRAINT "orders_user_id_fkey" FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

ALTER TABLE "public"."ratings"
  ADD CONSTRAINT "ratings_menu_item_id_fkey" FOREIGN KEY (menu_item_id) REFERENCES public.menu_items(id);

ALTER TABLE "public"."ratings"
  ADD CONSTRAINT "ratings_order_item_id_fkey" FOREIGN KEY (order_item_id) REFERENCES public.order_items(id) ON DELETE CASCADE;

ALTER TABLE "public"."ratings"
  ADD CONSTRAINT "ratings_user_id_fkey" FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

ALTER TABLE "public"."conversations"
  ADD CONSTRAINT "conversations_current_restaurant_id_fkey" FOREIGN KEY (current_restaurant_id) REFERENCES public.restaurants(id) ON DELETE SET NULL;

ALTER TABLE "public"."menu_items"
  ADD CONSTRAINT "menu_items_restaurant_id_fkey" FOREIGN KEY (restaurant_id) REFERENCES public.restaurants(id) ON DELETE CASCADE;

ALTER TABLE "public"."orders"
  ADD CONSTRAINT "orders_restaurant_id_fkey" FOREIGN KEY (restaurant_id) REFERENCES public.restaurants(id);

ALTER TABLE "public"."user_preferences"
  ADD CONSTRAINT "user_preferences_conversation_id_fkey" FOREIGN KEY (conversation_id) REFERENCES public.conversations(id) ON DELETE SET NULL;

ALTER TABLE "public"."user_preferences"
  ADD CONSTRAINT "user_preferences_superseded_by_fkey" FOREIGN KEY (superseded_by) REFERENCES public.user_preferences(id);

ALTER TABLE "public"."user_preferences"
  ADD CONSTRAINT "user_preferences_user_id_fkey" FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

ALTER TABLE "public"."user_summaries"
  ADD CONSTRAINT "user_summaries_user_id_fkey" FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

CREATE VIEW "public"."rated_items" WITH (security_invoker=true) AS  SELECT r.user_id,
    r.id AS rating_id,
    r.stars,
    r.comment,
    r.created_at AS rated_at,
    oi.order_id,
    r.order_item_id,
    r.menu_item_id,
    mi.name AS item_name,
    mi.restaurant_id,
    rest.name AS restaurant_name,
    rest.cuisine,
    mi.dish_family,
    mi.tags,
    mi.spice_level,
    mi.category
   FROM (((public.ratings r
     JOIN public.order_items oi ON ((oi.id = r.order_item_id)))
     JOIN public.menu_items mi ON ((mi.id = r.menu_item_id)))
     JOIN public.restaurants rest ON ((rest.id = mi.restaurant_id)));

REVOKE ALL ON TABLE "public"."rated_items" FROM "anon";

CREATE VIEW "public"."taste_affinity" WITH (security_invoker=true) AS  WITH item_signals AS (
         SELECT ri.user_id,
            ri.cuisine,
            ri.dish_family,
            ri.tags,
            ri.spice_level,
            (((ri.stars - 3))::numeric / 2.0) AS signal,
            ri.rated_at AS ts
           FROM public.rated_items ri
        UNION ALL
         SELECT o.user_id,
            rest.cuisine,
            mi.dish_family,
            mi.tags,
            mi.spice_level,
            0.25 AS signal,
            o.confirmed_at AS ts
           FROM (((public.orders o
             JOIN public.order_items oi ON ((oi.order_id = o.id)))
             JOIN public.menu_items mi ON ((mi.id = oi.menu_item_id)))
             JOIN public.restaurants rest ON ((rest.id = o.restaurant_id)))
          WHERE ((o.status = 'confirmed'::text) AND (NOT (EXISTS ( SELECT 1
                   FROM public.ratings r
                  WHERE (r.order_item_id = oi.id)))))
        ), weighted AS (
         SELECT s.user_id,
            s.cuisine,
            s.dish_family,
            s.tags,
            s.spice_level,
            s.signal,
            s.ts,
            exp((((- EXTRACT(epoch FROM (now() - s.ts))) / (86400)::numeric) / (45)::numeric)) AS weight
           FROM item_signals s
        ), signals AS (
         SELECT weighted.user_id,
            'dish_family'::text AS attribute_type,
            weighted.dish_family AS attribute_value,
            weighted.signal,
            weighted.weight,
            weighted.ts
           FROM weighted
        UNION ALL
         SELECT weighted.user_id,
            'cuisine'::text AS attribute_type,
            weighted.cuisine AS attribute_value,
            weighted.signal,
            weighted.weight,
            weighted.ts
           FROM weighted
        UNION ALL
         SELECT weighted.user_id,
            'spice'::text AS attribute_type,
            (weighted.spice_level)::text AS attribute_value,
            weighted.signal,
            weighted.weight,
            weighted.ts
           FROM weighted
        UNION ALL
         SELECT w.user_id,
            'tag'::text AS attribute_type,
            t.tag AS attribute_value,
            w.signal,
            w.weight,
            w.ts
           FROM (weighted w
             CROSS JOIN LATERAL unnest(w.tags) t(tag))
        UNION ALL
         SELECT p.user_id,
                CASE
                    WHEN (p.kind = 'cuisine'::text) THEN 'cuisine'::text
                    ELSE 'term'::text
                END AS attribute_type,
            p.subject AS attribute_value,
            ((p.strength)::numeric / 2.0) AS signal,
            (1)::numeric AS weight,
            p.created_at AS ts
           FROM public.user_preferences p
          WHERE ((p.status = 'active'::text) AND (p.kind = ANY (ARRAY['like'::text, 'dislike'::text, 'cuisine'::text])))
        )
 SELECT user_id,
    attribute_type,
    attribute_value,
    (round(sum((signal * weight)), 3))::numeric(6,3) AS score,
    (count(*))::integer AS signals,
    max(ts) AS last_signal_at
   FROM signals
  GROUP BY user_id, attribute_type, attribute_value;

REVOKE ALL ON TABLE "public"."taste_affinity" FROM "anon";

CREATE INDEX menu_items_restaurant_id_idx ON public.menu_items USING btree (restaurant_id);

CREATE INDEX messages_conversation_id_idx ON public.messages USING btree (conversation_id, created_at);

CREATE INDEX order_items_order_id_idx ON public.order_items USING btree (order_id);

CREATE INDEX orders_user_id_idx ON public.orders USING btree (user_id, created_at DESC);

CREATE INDEX ratings_user_id_idx ON public.ratings USING btree (user_id);

CREATE UNIQUE INDEX user_preferences_one_active_idx ON public.user_preferences USING btree (user_id, kind, subject)
  WHERE (status = 'active'::text);

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION internal.handle_new_user();

CREATE TRIGGER agent_settings_touch_updated_at
  BEFORE UPDATE ON public.agent_settings
  FOR EACH ROW
  EXECUTE FUNCTION internal.touch_updated_at();

CREATE TRIGGER conversations_touch_updated_at
  BEFORE UPDATE ON public.conversations
  FOR EACH ROW
  EXECUTE FUNCTION internal.touch_updated_at();

CREATE TRIGGER message_feedback_touch_updated_at
  BEFORE UPDATE ON public.message_feedback
  FOR EACH ROW
  EXECUTE FUNCTION internal.touch_updated_at();

CREATE TRIGGER messages_bump_conversation
  AFTER INSERT ON public.messages
  FOR EACH ROW
  EXECUTE FUNCTION internal.bump_conversation();

CREATE TRIGGER profiles_touch_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW
  EXECUTE FUNCTION internal.touch_updated_at();

CREATE TRIGGER ratings_touch_updated_at
  BEFORE UPDATE ON public.ratings
  FOR EACH ROW
  EXECUTE FUNCTION internal.touch_updated_at();

CREATE TRIGGER user_preferences_touch_updated_at
  BEFORE UPDATE ON public.user_preferences
  FOR EACH ROW
  EXECUTE FUNCTION internal.touch_updated_at();

CREATE POLICY "agent_settings_admin_select" ON "public"."agent_settings"
  FOR SELECT
  TO "authenticated"
  USING (( SELECT internal.is_admin() AS is_admin));

CREATE POLICY "agent_settings_admin_update" ON "public"."agent_settings"
  FOR UPDATE
  TO "authenticated"
  USING (( SELECT internal.is_admin() AS is_admin))
  WITH CHECK (( SELECT internal.is_admin() AS is_admin));

CREATE POLICY "menu_items_select" ON "public"."menu_items"
  FOR SELECT
  TO "authenticated"
  USING (true);

CREATE POLICY "order_items_select" ON "public"."order_items"
  FOR SELECT
  TO "authenticated"
  USING ((EXISTS ( SELECT 1
   FROM public.orders o
  WHERE (o.id = order_items.order_id))));

CREATE POLICY "orders_select" ON "public"."orders"
  FOR SELECT
  TO "authenticated"
  USING (((user_id = ( SELECT auth.uid() AS uid)) OR ( SELECT internal.is_admin() AS is_admin)));

CREATE POLICY "profiles_select" ON "public"."profiles"
  FOR SELECT
  TO "authenticated"
  USING (((id = ( SELECT auth.uid() AS uid)) OR ( SELECT internal.is_admin() AS is_admin)));

CREATE POLICY "profiles_update_own" ON "public"."profiles"
  FOR UPDATE
  TO "authenticated"
  USING ((id = ( SELECT auth.uid() AS uid)))
  WITH CHECK ((id = ( SELECT auth.uid() AS uid)));

CREATE POLICY "ratings_select" ON "public"."ratings"
  FOR SELECT
  TO "authenticated"
  USING (((user_id = ( SELECT auth.uid() AS uid)) OR ( SELECT internal.is_admin() AS is_admin)));

CREATE POLICY "restaurants_select" ON "public"."restaurants"
  FOR SELECT
  TO "authenticated"
  USING (true);

CREATE POLICY "user_preferences_select" ON "public"."user_preferences"
  FOR SELECT
  TO "authenticated"
  USING (((user_id = ( SELECT auth.uid() AS uid)) OR ( SELECT internal.is_admin() AS is_admin)));

CREATE POLICY "user_summaries_admin_insert" ON "public"."user_summaries"
  FOR INSERT
  TO "authenticated"
  WITH CHECK (( SELECT internal.is_admin() AS is_admin));

CREATE POLICY "user_summaries_admin_select" ON "public"."user_summaries"
  FOR SELECT
  TO "authenticated"
  USING (( SELECT internal.is_admin() AS is_admin));

CREATE POLICY "user_summaries_admin_update" ON "public"."user_summaries"
  FOR UPDATE
  TO "authenticated"
  USING (( SELECT internal.is_admin() AS is_admin))
  WITH CHECK (( SELECT internal.is_admin() AS is_admin));

REVOKE ALL ON FUNCTION "internal"."bump_conversation"() FROM PUBLIC;

REVOKE ALL ON FUNCTION "internal"."handle_new_user"() FROM PUBLIC;

REVOKE ALL ON FUNCTION "internal"."is_admin"() FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "internal"."is_admin"() TO "authenticated", "service_role";

REVOKE ALL ON FUNCTION "internal"."order_is_served"(timestamp WITH time zone) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "internal"."order_is_served"(timestamp WITH time zone) TO "authenticated", "service_role";

REVOKE ALL ON FUNCTION "internal"."touch_updated_at"() FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "public"."cancel_order"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."cancel_order"(uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."cancel_order"(uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."cancel_order"(uuid) TO "service_role";

GRANT EXECUTE ON FUNCTION "public"."confirm_order"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."confirm_order"(uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."confirm_order"(uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."confirm_order"(uuid) TO "service_role";

GRANT EXECUTE ON FUNCTION "public"."create_draft_order"(uuid, jsonb, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."create_draft_order"(uuid, jsonb, uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."create_draft_order"(uuid, jsonb, uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."create_draft_order"(uuid, jsonb, uuid) TO "service_role";

GRANT EXECUTE ON FUNCTION "public"."delete_provider_key"(text) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."delete_provider_key"(text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."delete_provider_key"(text) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."delete_provider_key"(text) TO "service_role";

REVOKE ALL ON FUNCTION "public"."get_provider_key"(text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."get_provider_key"(text) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."get_provider_key"(text) TO "service_role";

GRANT EXECUTE ON FUNCTION "public"."provider_key_status"() TO "authenticated";

REVOKE ALL ON FUNCTION "public"."provider_key_status"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."provider_key_status"() TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."provider_key_status"() TO "service_role";

GRANT EXECUTE ON FUNCTION "public"."rate_order_item"(uuid, smallint, text) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."rate_order_item"(uuid, smallint, text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."rate_order_item"(uuid, smallint, text) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."rate_order_item"(uuid, smallint, text) TO "service_role";

GRANT EXECUTE ON FUNCTION "public"."remember_preference"(text, text, smallint, text, text, text, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."remember_preference"(text, text, smallint, text, text, text, uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."remember_preference"(text, text, smallint, text, text, text, uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."remember_preference"(text, text, smallint, text, text, text, uuid) TO "service_role";

GRANT EXECUTE ON FUNCTION "public"."retract_preference"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."retract_preference"(uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."retract_preference"(uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."retract_preference"(uuid) TO "service_role";

GRANT EXECUTE ON FUNCTION "public"."set_provider_key"(text, text) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."set_provider_key"(text, text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."set_provider_key"(text, text) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."set_provider_key"(text, text) TO "service_role";

GRANT USAGE ON SCHEMA "internal" TO "authenticated", "service_role";

REVOKE ALL ON TABLE "public"."agent_settings" FROM "authenticated";

GRANT SELECT, UPDATE ON TABLE "public"."agent_settings" TO "authenticated";

REVOKE ALL ON TABLE "public"."agent_settings" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."agent_settings" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."agent_settings" TO "service_role";

REVOKE ALL ON TABLE "public"."conversations" FROM "authenticated";

REVOKE ALL ("current_restaurant_id") ON TABLE "public"."conversations" FROM "authenticated";

GRANT UPDATE ("current_restaurant_id") ON TABLE "public"."conversations" TO "authenticated";

REVOKE ALL ("title") ON TABLE "public"."conversations" FROM "authenticated";

GRANT UPDATE ("title") ON TABLE "public"."conversations" TO "authenticated";

GRANT DELETE, INSERT, SELECT ON TABLE "public"."conversations" TO "authenticated";

REVOKE ALL ON TABLE "public"."conversations" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."conversations" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."conversations" TO "service_role";

REVOKE ALL ON TABLE "public"."menu_items" FROM "authenticated";

GRANT SELECT ON TABLE "public"."menu_items" TO "authenticated";

REVOKE ALL ON TABLE "public"."menu_items" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."menu_items" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."menu_items" TO "service_role";

REVOKE ALL ON TABLE "public"."message_feedback" FROM "authenticated";

GRANT INSERT, SELECT, UPDATE ON TABLE "public"."message_feedback" TO "authenticated";

REVOKE ALL ON TABLE "public"."message_feedback" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."message_feedback" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."message_feedback" TO "service_role";

REVOKE ALL ON TABLE "public"."messages" FROM "authenticated";

GRANT INSERT, SELECT ON TABLE "public"."messages" TO "authenticated";

REVOKE ALL ON TABLE "public"."messages" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."messages" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."messages" TO "service_role";

REVOKE ALL ON TABLE "public"."order_items" FROM "authenticated";

GRANT SELECT ON TABLE "public"."order_items" TO "authenticated";

REVOKE ALL ON TABLE "public"."order_items" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."order_items" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."order_items" TO "service_role";

REVOKE ALL ON TABLE "public"."orders" FROM "authenticated";

GRANT SELECT ON TABLE "public"."orders" TO "authenticated";

REVOKE ALL ON TABLE "public"."orders" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."orders" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."orders" TO "service_role";

REVOKE ALL ON TABLE "public"."profiles" FROM "authenticated";

REVOKE ALL ("display_name") ON TABLE "public"."profiles" FROM "authenticated";

GRANT UPDATE ("display_name") ON TABLE "public"."profiles" TO "authenticated";

REVOKE ALL ("locale") ON TABLE "public"."profiles" FROM "authenticated";

GRANT UPDATE ("locale") ON TABLE "public"."profiles" TO "authenticated";

GRANT SELECT ON TABLE "public"."profiles" TO "authenticated";

REVOKE ALL ON TABLE "public"."profiles" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."profiles" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."profiles" TO "service_role";

REVOKE ALL ON TABLE "public"."ratings" FROM "authenticated";

GRANT SELECT ON TABLE "public"."ratings" TO "authenticated";

REVOKE ALL ON TABLE "public"."ratings" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."ratings" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."ratings" TO "service_role";

REVOKE ALL ON TABLE "public"."restaurants" FROM "authenticated";

GRANT SELECT ON TABLE "public"."restaurants" TO "authenticated";

REVOKE ALL ON TABLE "public"."restaurants" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."restaurants" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."restaurants" TO "service_role";

REVOKE ALL ON TABLE "public"."user_preferences" FROM "authenticated";

GRANT SELECT ON TABLE "public"."user_preferences" TO "authenticated";

REVOKE ALL ON TABLE "public"."user_preferences" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."user_preferences" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."user_preferences" TO "service_role";

REVOKE ALL ON TABLE "public"."user_summaries" FROM "authenticated";

GRANT INSERT, SELECT, UPDATE ON TABLE "public"."user_summaries" TO "authenticated";

REVOKE ALL ON TABLE "public"."user_summaries" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."user_summaries" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."user_summaries" TO "service_role";

REVOKE ALL ON TABLE "public"."rated_items" FROM "authenticated";

GRANT SELECT ON TABLE "public"."rated_items" TO "authenticated";

REVOKE ALL ON TABLE "public"."rated_items" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."rated_items" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."rated_items" TO "service_role";

REVOKE ALL ON TABLE "public"."taste_affinity" FROM "authenticated";

GRANT SELECT ON TABLE "public"."taste_affinity" TO "authenticated";

REVOKE ALL ON TABLE "public"."taste_affinity" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."taste_affinity" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."taste_affinity" TO "service_role";

ALTER TABLE "public"."conversations"
  ADD CONSTRAINT "conversations_user_id_fkey" FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

CREATE VIEW "public"."conversation_overview" WITH (security_invoker=true) AS  SELECT c.id,
    c.user_id,
    p.email,
    p.display_name,
    c.title,
    c.current_restaurant_id,
    c.created_at,
    c.updated_at,
    (( SELECT count(*) AS count
           FROM public.messages m
          WHERE (m.conversation_id = c.id)))::integer AS message_count,
    (( SELECT count(*) AS count
           FROM (public.message_feedback f
             JOIN public.messages m ON ((m.id = f.message_id)))
          WHERE ((m.conversation_id = c.id) AND f.helpful)))::integer AS helpful_count,
    (( SELECT count(*) AS count
           FROM (public.message_feedback f
             JOIN public.messages m ON ((m.id = f.message_id)))
          WHERE ((m.conversation_id = c.id) AND (NOT f.helpful))))::integer AS unhelpful_count
   FROM (public.conversations c
     JOIN public.profiles p ON ((p.id = c.user_id)));

REVOKE ALL ON TABLE "public"."conversation_overview" FROM "anon";

CREATE VIEW "public"."user_overview" WITH (security_invoker=true) AS  SELECT id,
    email,
    display_name,
    created_at,
    (( SELECT count(*) AS count
           FROM public.user_preferences up
          WHERE ((up.user_id = p.id) AND (up.status = 'active'::text))))::integer AS active_preferences,
    (( SELECT count(*) AS count
           FROM public.orders o
          WHERE (o.user_id = p.id)))::integer AS orders_count,
    (( SELECT count(*) AS count
           FROM public.ratings r
          WHERE (r.user_id = p.id)))::integer AS ratings_count,
    (( SELECT count(*) AS count
           FROM public.conversations c
          WHERE (c.user_id = p.id)))::integer AS conversations_count,
    GREATEST(( SELECT max(c.updated_at) AS max
           FROM public.conversations c
          WHERE (c.user_id = p.id)), ( SELECT max(o.created_at) AS max
           FROM public.orders o
          WHERE (o.user_id = p.id)), ( SELECT max(r.updated_at) AS max
           FROM public.ratings r
          WHERE (r.user_id = p.id)), ( SELECT max(up.updated_at) AS max
           FROM public.user_preferences up
          WHERE (up.user_id = p.id))) AS last_active_at
   FROM public.profiles p;

REVOKE ALL ON TABLE "public"."user_overview" FROM "anon";

CREATE INDEX conversations_user_id_idx ON public.conversations USING btree (user_id, updated_at DESC);

CREATE POLICY "conversations_delete_own" ON "public"."conversations"
  FOR DELETE
  TO "authenticated"
  USING ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY "conversations_insert_own" ON "public"."conversations"
  FOR INSERT
  TO "authenticated"
  WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY "conversations_select" ON "public"."conversations"
  FOR SELECT
  TO "authenticated"
  USING (((user_id = ( SELECT auth.uid() AS uid)) OR ( SELECT internal.is_admin() AS is_admin)));

CREATE POLICY "conversations_update_own" ON "public"."conversations"
  FOR UPDATE
  TO "authenticated"
  USING ((user_id = ( SELECT auth.uid() AS uid)))
  WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));

REVOKE ALL ON TABLE "public"."conversation_overview" FROM "authenticated";

GRANT SELECT ON TABLE "public"."conversation_overview" TO "authenticated";

REVOKE ALL ON TABLE "public"."conversation_overview" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."conversation_overview" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."conversation_overview" TO "service_role";

REVOKE ALL ON TABLE "public"."user_overview" FROM "authenticated";

GRANT SELECT ON TABLE "public"."user_overview" TO "authenticated";

REVOKE ALL ON TABLE "public"."user_overview" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."user_overview" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."user_overview" TO "service_role";

CREATE POLICY "message_feedback_insert_own" ON "public"."message_feedback"
  FOR INSERT
  TO "authenticated"
  WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM (public.messages m
     JOIN public.conversations c ON ((c.id = m.conversation_id)))
  WHERE ((m.id = message_feedback.message_id) AND (m.role = 'assistant'::text) AND (c.user_id = ( SELECT auth.uid() AS uid)))))));

CREATE POLICY "message_feedback_select" ON "public"."message_feedback"
  FOR SELECT
  TO "authenticated"
  USING (((user_id = ( SELECT auth.uid() AS uid)) OR ( SELECT internal.is_admin() AS is_admin)));

CREATE POLICY "message_feedback_update_own" ON "public"."message_feedback"
  FOR UPDATE
  TO "authenticated"
  USING ((user_id = ( SELECT auth.uid() AS uid)))
  WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM (public.messages m
     JOIN public.conversations c ON ((c.id = m.conversation_id)))
  WHERE ((m.id = message_feedback.message_id) AND (m.role = 'assistant'::text) AND (c.user_id = ( SELECT auth.uid() AS uid)))))));

CREATE POLICY "messages_insert_own" ON "public"."messages"
  FOR INSERT
  TO "authenticated"
  WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM public.conversations c
  WHERE ((c.id = messages.conversation_id) AND (c.user_id = ( SELECT auth.uid() AS uid)))))));

CREATE POLICY "messages_select" ON "public"."messages"
  FOR SELECT
  TO "authenticated"
  USING (((user_id = ( SELECT auth.uid() AS uid)) OR ( SELECT internal.is_admin() AS is_admin)));

-- Hand-added: the diff does not emit schema-level revokes (new schemas carry no client grants,
-- this keeps it explicit). adk belongs to the agent's session store, which connects as postgres.
revoke all on schema adk from public, anon, authenticated;
revoke all on schema internal from public, anon;
