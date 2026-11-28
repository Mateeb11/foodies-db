-- Put the demo accounts back to the seed: remove everything created after the seed ran
-- (conversations, messages, orders, ratings, preferences, cached summaries, ADK sessions) and revive
-- seed preferences that a later change superseded or retracted.
-- Run against the hosted project with a privileged connection, e.g. `psql "$SUPABASE_DB_URL" -f scripts/reset-demo.sql`.
begin;

create temp table cutoff on commit drop as
select max(created_at) + interval '2 minutes' as at
from public.profiles
where email like '%@foodies.demo';

-- Seed preferences changed after the seed: back to active (only active rows get superseded/retracted).
update public.user_preferences p
set status = 'active', superseded_by = null
from cutoff c
where p.created_at <= c.at and p.updated_at > c.at and p.status <> 'active';

update public.user_preferences p set superseded_by = null
from cutoff c where p.created_at > c.at;
delete from public.user_preferences p using cutoff c where p.created_at > c.at;

delete from public.ratings r using cutoff c where r.created_at > c.at;
delete from public.orders o using cutoff c where o.created_at > c.at;  -- order lines cascade
delete from public.messages m using cutoff c where m.created_at > c.at;
delete from public.conversations v using cutoff c where v.created_at > c.at;
delete from public.user_summaries;

-- ADK sessions whose conversation no longer exists (session id = conversation id).
delete from adk.sessions s
where not exists (select 1 from public.conversations v where v.id::text = s.id);

commit;
