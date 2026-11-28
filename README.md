# foodies-db

Database for **Foodies**, an AI food-ordering assistant that works across every restaurant on the
platform. One account, one portable taste profile: what you say in chat, order and rate at restaurant A
shapes grounded, explained recommendations at restaurant B.

This repo owns the Postgres schema, row-level security, RPCs, Vault usage, demo seed and pgTAP tests.
It is deployed to Supabase (Postgres 17). Only `foodies-core` talks to it.

## Live demo

- App: **https://foodies-taste.vercel.app** (sign in with a demo account below; credentials are provided
  privately with the submission)
- Agent API: https://foodies-agent.onrender.com (`/health`). Free tier: it sleeps when idle, so the first
  request after a while takes up to about a minute; the app shows a "waking up" note and retries.

Demo accounts (credentials are provided privately with the submission):

| Email | Who |
|---|---|
| `layla@foodies.demo` | spice lover; rated Butter Chicken 5★ at Spice Route (try "I'm at Tandoor House, what should I get?") |
| `omar@foodies.demo` | vegetarian, peanut allergy, budget-minded |
| `noura@foodies.demo` | gluten-free, loves salmon |
| `faisal@foodies.demo` | burgers and grills |
| `reem@foodies.demo` | sweet tooth |
| `hana@foodies.demo`, `yousef@foodies.demo` | new users with no history |
| `admin@foodies.demo` | platform admin (`/admin`: settings, conversations, feedback, users) |

## Schema

Three schemas: **`public`** (exposed through the API: tables, views, RPCs), **`internal`** (helpers used
by policies and RPCs, never exposed) and **`adk`** (empty; the agent's session store creates its own tables).

| Table | Purpose |
|---|---|
| `profiles` | One row per auth user (created by a trigger on `auth.users`): email, display name, locale |
| `restaurants` | 10 restaurants with cuisine, district, coordinates and geofence radius |
| `menu_items` | Menu with price (SAR), category, veg/vegan, spice 0–3, ingredients, allergens, dish family, tags |
| `conversations` | Chat sessions (id doubles as the agent session id) |
| `messages` | Append-only chat log, including the assistant's tool calls |
| `message_feedback` | 👍/👎 (+ comment) on assistant messages |
| `user_preferences` | Long-term memory: stated or inferred preferences, never overwritten |
| `orders`, `order_items` | Orders with name/price snapshots per line |
| `ratings` | 1–5 stars per order line |
| `user_summaries` | Cached AI-generated profile summary (admin only) |
| `agent_settings` | Single row: provider, model, reasoning, GenUI toggle, persona prompt. Column defaults are the product defaults: OpenRouter `google/gemini-3.5-flash-lite` (Gemini Flash-Lite, latest) and the full "Foodies" brand persona (English + Saudi Arabic voice); the seed inserts only `id = 1` |

| View | Purpose |
|---|---|
| `rated_items` | Each rating with item, restaurant, cuisine, dish family and tags (for explanations) |
| `taste_affinity` | Per user × attribute score from ratings, orders and likes (recency-weighted) |
| `conversation_overview` | Conversation list with message and feedback counts |
| `user_overview` | Per-user counts and last activity (admin dashboard) |

```mermaid
erDiagram
  profiles ||--o{ conversations : has
  profiles ||--o{ user_preferences : states
  profiles ||--o{ orders : places
  profiles ||--o{ ratings : gives
  profiles ||--o| user_summaries : "summarised by"
  conversations ||--o{ messages : contains
  messages ||--o| message_feedback : "rated by"
  conversations |o--o{ user_preferences : "stated in"
  conversations |o--o{ orders : "placed in"
  restaurants ||--o{ menu_items : offers
  restaurants ||--o{ orders : receives
  orders ||--o{ order_items : contains
  menu_items ||--o{ order_items : "snapshot of"
  order_items ||--o| ratings : "rated in"
  user_preferences |o--o| user_preferences : "superseded by"
```

## How long-term memory is stored

- **Preferences supersede, never overwrite.** `remember_preference` keeps at most one *active* row per
  (user, kind, subject). A changed value inserts a new row and marks the old one `superseded` with
  `superseded_by` pointing at the replacement, so the history ("spice 2 → spice 3") stays visible.
  Restating the same thing is a no-op; `retract_preference` marks a row `retracted`.
  Kinds: `allergy, diet, like, dislike, budget, spice, cuisine, other`.
- **Orders and ratings** are the behavioural memory. Order lines snapshot name and price; ratings are
  per line and only allowed once an order is served (30 s after confirmation, derived from
  `confirmed_at`, no background jobs).
- **`taste_affinity`** turns all of this into a portable profile. Each rating emits signals for the
  item's dish family, cuisine, spice level and every tag with value `(stars − 3) / 2`, decayed by
  `exp(−age_days / 45)`. Unrated confirmed lines count `+0.25` (decayed). Active likes/dislikes and
  cuisine preferences add `strength / 2` without decay. Allergy, diet, budget and spice are hard
  constraints, read from `user_preferences` directly. Shared `dish_family` values (e.g. Butter Chicken
  at Spice Route and Murgh Makhani at Tandoor House are both `butter_chicken`) make it cross-restaurant.

## Security (RLS)

- RLS is on for every table, with explicit grants; `anon` has no access to anything.
- Users read only their own profile, conversations, messages, feedback, preferences, orders and
  ratings. The platform admin (`app_metadata.role = 'platform_admin'`) can read all of them.
- Memory and order tables have **no client write grants**: writes go through `security definer` RPCs
  (`remember_preference`, `retract_preference`, `create_draft_order`, `confirm_order`, `cancel_order`,
  `rate_order_item`) that enforce supersede, snapshot and validation rules.
- Provider API keys live in **Supabase Vault**. Admins set/delete them and see `provider_key_status()`
  (never the key). Only the service role can call `get_provider_key`.
- Full matrix: [`docs/access.md`](docs/access.md). Every row has a pgTAP test.

## Local setup

Requires the [Supabase CLI](https://supabase.com/docs/guides/local-development/cli/getting-started) and Docker.

```sh
supabase start      # if the PostgREST image for the linked version is missing: supabase start -x postgrest
supabase db reset   # apply migrations + seed
supabase test db    # 9 pgTAP files, 142 tests
```

Changing the schema: edit `supabase/schemas/*.sql`, then follow
[`.claude/skills/schema-sync`](.claude/skills/schema-sync/SKILL.md)
(`supabase db schema declarative sync --no-apply --name <name>`, review, reset, test, drift check, bump
`supabase/SCHEMA_VERSION` for exposed changes).

## Run with Docker (migrator)

The `Dockerfile` builds a small migrator image (Alpine + `psql`, non-root). It does not run a database: it applies
`supabase/migrations` to whatever Postgres-compatible Supabase database `DATABASE_URL` points at, so it can set up
any Supabase project. A full local Supabase stack still comes from `supabase start` (which itself runs on Docker).

```sh
docker build -t foodies-db-migrator .
docker run --rm -e DATABASE_URL="postgresql://..." foodies-db-migrator                # migrations only
docker run --rm -e DATABASE_URL="postgresql://..." -e SEED=true foodies-db-migrator   # + seed (fresh database)
```

| Var | Meaning |
|---|---|
| `DATABASE_URL` | Privileged connection string (the `postgres` user; Supabase session pooler or direct). From a container, a local `supabase start` database is `postgresql://postgres:postgres@host.docker.internal:54322/postgres` |
| `SEED` | `true`: load `supabase/seed.sql` (demo users, restaurants, menus). Skipped if the database already has restaurants |
| `DEMO_DATA` | `true`: run `scripts/reset-demo.sql` (recorded demo history). Needs the `adk` tables, which the agent creates on first start (also on a local `supabase start` database: the seed uses the hosted project's restaurant and dish ids) |

Applied versions are recorded in `supabase_migrations.schema_migrations`, the table the Supabase CLI uses, so
re-running is a no-op and `supabase db push` agrees on what is already applied.

## Deploy

```sh
supabase link --project-ref "$SUPABASE_PROJECT_REF"
supabase db push --include-seed     # or: psql "$SUPABASE_DB_URL" -f supabase/seed.sql on a fresh database
```

The seed is for a fresh database only (it inserts fixed demo users).

The hosted demo accounts carry **real history**: the five personas' conversations (full transcripts with
the generative-UI cards), served and rated orders and evolving preferences were recorded by driving the
deployed agent API exactly like the web app (chat, Confirm, ratings), then exported to
[`supabase/demo-data.sql`](supabase/demo-data.sql) together with the matching ADK sessions, so old chats
can be continued. Timestamps are stored relative to load time, so the history always reads "2 days ago …
4 weeks ago".

To put the hosted demo back to that state after testing (wipes every demo user's data, keeps accounts
and profiles, loads `demo-data.sql`; Hana and Yousef end up empty). Needs the `adk` schema, which the
agent creates on first start:

```sh
psql "$SUPABASE_DB_URL" -v ON_ERROR_STOP=1 -f scripts/reset-demo.sql
```

`supabase/seed.sql` still seeds a short stub history for a fresh local database (the pgTAP tests use it). Its restaurants and dishes
have the hosted project's ids, so `reset-demo.sql` (or the migrator with `DEMO_DATA=true`) also loads the recorded
history into a local `supabase start` database once the agent has created the `adk` tables.

## Demo accounts

Credentials are provided privately with the submission.

| Email | Who | Story |
|---|---|---|
| `admin@foodies.demo` | Platform admin | Settings, logs, feedback, user profiles |
| `layla@foodies.demo` | Spice lover (medium → very hot) | Rated Butter Chicken 5★ at Spice Route → Murgh Makhani at Tandoor House |
| `omar@foodies.demo` | Vegetarian, peanut allergy, budget 35 → 50, mixes Arabic | Peanut and meat dishes hidden; Chana Masala at Spice Route |
| `noura@foodies.demo` | Coeliac, loves salmon, mild → medium | Only gluten-free items at Bella Napoli; Grilled Salmon |
| `faisal@foodies.demo` | Burgers and grills, went dairy-free | Double Smash 5★ at Ember; dairy dishes hidden from then on |
| `reem@foodies.demo` | Sweet tooth, writes in Saudi Arabic | Pistachio Kunafa 5★ at Najd Kitchen → Kunafa Nabulsieh at Cedar & Olive |
| `hana@foodies.demo`, `yousef@foodies.demo` | Empty | Build a profile from zero |

Menu notes and the one added dish family: [`docs/menu.md`](docs/menu.md).

## Known limitations

- A user can insert a fake `assistant` message into their *own* conversation through the API; it only
  affects their own log and feedback.
- Kitchen status is derived from time since confirmation (demo simulation, no real kitchen).
- Allergen data is curated demo data, not verified nutrition information; the agent should still tell
  users to confirm with the restaurant.
- The seed is not idempotent; it targets a fresh database (`supabase db reset` locally).
- No PostGIS or full-text search: with ~140 items, filtering and distance maths live in `foodies-core`.

## Part of Foodies

[foodies-db](https://github.com/Mateeb11/foodies-db) → [foodies-core](https://github.com/Mateeb11/foodies-core) → [foodies-agent](https://github.com/Mateeb11/foodies-agent) → [foodies-web](https://github.com/Mateeb11/foodies-web). Each layer only talks to the next one.

**Start here:** the [foodies-agent README](https://github.com/Mateeb11/foodies-agent#start-here) has the overview, the Part 2 challenge, key decisions and eval results.
