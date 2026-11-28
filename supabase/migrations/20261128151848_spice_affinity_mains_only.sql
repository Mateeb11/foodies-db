-- Spice affinity from starters and mains only (same columns, so replace in place).
CREATE OR REPLACE VIEW "public"."taste_affinity" WITH (security_invoker=true) AS  WITH item_signals AS (
         SELECT ri.user_id,
            ri.cuisine,
            ri.dish_family,
            ri.tags,
            ri.spice_level,
            ri.category,
            (((ri.stars - 3))::numeric / 2.0) AS signal,
            ri.rated_at AS ts
           FROM public.rated_items ri
        UNION ALL
         SELECT o.user_id,
            rest.cuisine,
            mi.dish_family,
            mi.tags,
            mi.spice_level,
            mi.category,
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
            s.category,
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
          WHERE (weighted.category = ANY (ARRAY['starter'::text, 'main'::text]))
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

REVOKE ALL ON TABLE "public"."taste_affinity" FROM "authenticated";

GRANT SELECT ON TABLE "public"."taste_affinity" TO "authenticated";

REVOKE ALL ON TABLE "public"."taste_affinity" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."taste_affinity" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."taste_affinity" TO "service_role";
