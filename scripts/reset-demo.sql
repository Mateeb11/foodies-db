-- Put the demo accounts back to the recorded demo state:
--   1. wipe every demo user's data (conversations, messages, feedback, preferences, orders, ratings,
--      cached summaries and ADK sessions/state); accounts and profiles stay untouched,
--   2. load supabase/demo-data.sql: the five personas' real history (recorded through the product),
--      with timestamps relative to now so it always reads "2 days ago … 4 weeks ago",
--   3. Hana and Yousef stay empty.
-- Run against the hosted project with a privileged connection, from the repo root:
--   psql "$SUPABASE_DB_URL" -v ON_ERROR_STOP=1 -f scripts/reset-demo.sql
-- Needs the `adk` schema, which the agent creates on its first start.
begin;

create temp table demo_users on commit drop as
select id from public.profiles where email like '%@foodies.demo' and email <> 'admin@foodies.demo';

delete from adk.sessions where app_name = 'foodies' and user_id in (select id::text from demo_users);  -- events cascade
delete from adk.user_states where app_name = 'foodies' and user_id in (select id::text from demo_users);
update public.user_preferences set superseded_by = null where user_id in (select id from demo_users);
delete from public.user_preferences where user_id in (select id from demo_users);
delete from public.ratings where user_id in (select id from demo_users);
delete from public.orders where user_id in (select id from demo_users);                -- order lines cascade
delete from public.conversations where user_id in (select id from demo_users);         -- messages, feedback cascade
delete from public.user_summaries where user_id in (select id from demo_users);

\ir ../supabase/demo-data.sql

commit;
