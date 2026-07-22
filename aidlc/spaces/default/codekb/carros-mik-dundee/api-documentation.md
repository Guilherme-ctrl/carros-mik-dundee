# API Documentation — Carros Mik Dundee

> Reverse-engineered artifact. Adapted pass, 2026-07-22. Brief by design — this bugfix touches CI, not the API surface.

## Authoritative reference

Neither app owns a server. Every external surface is the shared **Supabase** backend (Postgres/PostgREST, Auth, Realtime, Edge Functions), consumed by `apps/flutter_app/` via `supabase_flutter` (only from `*_remote_datasource.dart`) and by `apps/web_app/` via `@supabase/supabase-js` (through the single `src/lib/supabase.ts` singleton).

The **now-authoritative, consolidated cross-app API reference** is:

- **`packages/contracts/supabase-surface.md`** — created by the restructuring intent; enumerates the tables, RPCs, and edge functions both apps depend on, in one place. Prefer it over re-deriving per-app tables.

## Surface summary (see `packages/contracts/supabase-surface.md` for detail)

- **Auth:** `signInWithPassword`, `signOut`, session/user resolution, `onAuthStateChange` (web).
- **Tables (PostgREST):** `user_roles`, `push_tokens` (mobile), `cars`, `car_locations`, `requests`, `request_comments`, `request_history`, `leaders`, `notifications`, `profiles` (view, web).
- **RPCs:** `update_request_status` (both), `upsert_car_location` + `debug_auth_uid` (mobile — the latter debug-only, see quality assessment), `assign_car_to_request` / `reassign_car` / `get_driver_users` (web).
- **Edge functions:** `set-mission-outcome` (mobile); `create-user` / `list-users` / `update-user-role` / `deactivate-user` (web); plus webhook-facing `on-outcome-set` / `on-request-assigned` / `on-status-updated` / `update-car-status` invoked by neither client directly.
- **Realtime:** channels on `requests`, `request_comments`, `notifications` (both); `cars`, `car_locations`, `request_history` (web).

## Contract consistency

Cross-referenced against `supabase/migrations/` and `supabase/functions/` in the prior full pass: all tables, RPCs, and edge functions both apps call exist and match; no dangling references. There is **no compile-time contract check** between the two apps and the Supabase schema — a migration or RPC-signature change surfaces only at runtime. `packages/contracts/supabase-surface.md` now serves as the human-maintained guard against silent drift, but is documentation, not an enforced check.
