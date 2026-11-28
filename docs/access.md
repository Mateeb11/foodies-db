# Access matrix

Every row is backed by a pgTAP test in `supabase/tests/`. "Own" means `user_id = auth.uid()`.
"Admin" means an `authenticated` JWT with `app_metadata.role = 'platform_admin'` (`internal.is_admin()`).
`anon` gets nothing anywhere (not even menus): there is no sign-up and the app is behind sign-in.

| Object | authenticated | admin | service_role | Test |
|---|---|---|---|---|
| `restaurants`, `menu_items` | select | select | all | 001 |
| `profiles` | select own; update own `display_name`, `locale` | select all | all | 002 |
| `conversations` | select/insert/delete own; update own `title`, `current_restaurant_id` | select all | all | 007 |
| `messages` | select own; insert into own conversation (append-only) | select all | all | 007 |
| `message_feedback` | select own; insert/update own, only on an `assistant` message of an own conversation | select all | all | 007 |
| `user_preferences` | select own; writes only via `remember_preference` / `retract_preference` | select all | all | 003 |
| `orders`, `order_items` | select own; writes only via `create_draft_order` / `confirm_order` / `cancel_order` | select all | all | 004 |
| `ratings` | select own; writes only via `rate_order_item` | select all | all | 005 |
| `user_summaries` | none | select/insert/update | all | 008 |
| `agent_settings` | none | select/update | all | 008 |
| views (`rated_items`, `taste_affinity`, `conversation_overview`, `user_overview`) | select (base-table RLS applies, `security_invoker`) | select | select | 001, 006 |
| `set_provider_key`, `delete_provider_key`, `provider_key_status` | execute, but raise `42501` unless admin | execute | execute | 008 |
| `get_provider_key` | no execute | no execute | execute | 008 |
| `vault.*` | no access | no access | via `get_provider_key` | 008 |
| schema `internal` | usage (for policies) | usage | usage | 001 |
| schema `adk` | none | none | none (agent connects as `postgres`) | 001 |
| `anon` | nothing | | | 001 |
