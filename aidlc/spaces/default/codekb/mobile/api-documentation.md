# API Documentation — `mobile/`

> Reverse-engineered artifact. Scope: `mobile/` Flutter package. First RE pass, 2026-07-20.

`mobile/` has no server of its own. Every external surface is the shared
**Supabase** backend (Postgres/PostgREST, Auth, Realtime, Edge Functions),
consumed through `supabase_flutter`. All calls originate from
`*_remote_datasource.dart` files — the only place `Supabase.instance.client`
is referenced.

## Auth API

| Call | Used in | Purpose |
|---|---|---|
| `auth.signInWithPassword(email, password)` | `auth_remote_datasource.dart` | Email/password sign-in |
| `auth.signOut()` | `auth_remote_datasource.dart` | Sign out |
| `auth.currentSession` / `auth.currentUser` | `auth_remote_datasource.dart` | Session/user resolution |

## Postgres Tables (PostgREST via `.from()`)

| Table | Operations | Notes |
|---|---|---|
| `user_roles` | `select('role').eq('user_id', …).maybeSingle()` | Role gate on login; throws `"Acesso não configurado"` if the row is absent |
| `push_tokens` | `upsert({user_id, push_token, updated_at})` | FCM token registration/refresh |
| `cars` | `select('id').eq('driver_user_id', …).maybeSingle()` | Resolve the signed-in driver's car; duplicated (uncached) in `StartLocationTracking` |
| `requests` | `select('*, leaders(name, phone)').eq('assigned_car_id', …).order('created_at', desc)`; `update({outcome:'not_found'}).eq('id', …)` | Mission list with leader join; "not found" outcome write |
| `request_comments` | `select(...).eq('request_id', …).order('created_at', asc).limit(50)`; `insert({request_id, author_id, content})` | Mission comment thread |
| `notifications` | `select().eq('user_id', …).order('created_at', desc).limit(50)`; `update({read_at:…}).eq('id', …)` | In-app notification list + mark-as-read |

## Postgres RPCs (`.rpc()`)

| RPC | Signature | Purpose |
|---|---|---|
| `update_request_status` | `(p_request_id, p_new_status)` | Governed mission status transition (defined in `supabase/migrations/…000007`, `…000010`) |
| `upsert_car_location` | `(p_car_id, p_latitude, p_longitude, p_accuracy, p_recorded_at)` | GPS location upload (defined in `…000016`) |
| `debug_auth_uid` | `()` | **Debug-only** — logs server-side `auth.uid()`; called on every `StartLocationTracking` invocation. See `code-quality-assessment.md`. |

## Edge Functions (`functions.invoke`)

| Function | Called from | Purpose |
|---|---|---|
| `set-mission-outcome` | Mission outcome flow | Atomically sets `outcome=found` + `status=completed`, releases the car, writes history. Response checked for HTTP 200. |

Backend also ships `create-user`, `deactivate-user`, `list-users`,
`update-user-role`, `update-car-status`, `on-outcome-set`,
`on-request-assigned`, `on-status-updated` — **not called from `mobile/`**
(admin-facing, used by `web/`, or DB-webhook triggered). See `web/`'s
`api-documentation.md` and `dependencies.md`.

## Realtime Subscriptions (`.channel().onPostgresChanges()`)

| Channel | Table | Filter | Purpose |
|---|---|---|---|
| `driver-missions-<carId>` | `requests` | none (all events) | Re-fetch trigger on any request change (REPLICA IDENTITY FULL limits server-side filtering — documented in code) |
| `comments-<requestId>` | `request_comments` | INSERT, `request_id=eq.<id>` | Live comment thread |
| `notifications-mobile-<userId>` | `notifications` | all events, `user_id=eq.<id>` | On INSERT, fires a local notification |

## Push Notifications (Firebase Cloud Messaging)

- `FirebaseMessaging.instance.getToken()` / `onTokenRefresh` — token is pushed to Supabase `push_tokens` via `UpdatePushToken` use case.
- `onMessageOpenedApp` + `getInitialMessage` — deep-links into `/missions/`.
- Background handler is an intentional no-op isolate; terminated-state notifications rely on Realtime resync on next app open.

## Contract Consistency

Cross-referenced against `supabase/migrations/` and `supabase/functions/`:
all tables, RPCs, and the edge function `mobile/` calls exist and match.
No dangling references found. There is, however, **no compile-time contract
check** between `mobile/`, `web/`, and the Supabase schema — a migration or
RPC signature change on the backend side would only surface at runtime.
