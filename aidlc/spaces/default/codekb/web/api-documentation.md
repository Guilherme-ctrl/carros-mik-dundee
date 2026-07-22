# API Documentation — `web/`

> Reverse-engineered artifact. Scope: `web/` React+Vite package. First RE pass, 2026-07-20.

`web/` has no server of its own. Every external surface is the shared
**Supabase** backend, consumed through `@supabase/supabase-js` via the
single client singleton `src/lib/supabase.ts`.

## Auth API

| Call | Used in | Purpose |
|---|---|---|
| `auth.signInWithPassword` | `auth/LoginPage.tsx` / `useAuth` | Email/password sign-in |
| `auth.getSession` | `useAuth` | Session bootstrap |
| `auth.getUser` (5×) | multiple features | Current-user resolution |
| `auth.onAuthStateChange` | `AuthProvider` | React to session changes |
| `auth.signOut` | `useAuth` | Sign out |

## Postgres Tables (`supabase.from(...)`)

| Table | Operations | Used in |
|---|---|---|
| `requests` | select, insert, update, cancel; + realtime | `requests/useRequests.ts`, `RequestsListPage.tsx`, `KanbanPage.tsx`, `dashboard/DashboardPage.tsx` |
| `user_roles` | select role | `auth/useAuth.ts` |
| `leaders` | select/insert/update/delete | `leaders/useLeaders.ts`, `requests/RequestDetailSidebar.tsx` |
| `cars` | select/insert/update/delete | `cars/useCars.ts`, `requests/RequestDetailSidebar.tsx` |
| `car_locations` | select; + realtime | `dashboard/useCarLocations.ts`, `dashboard/MapPanel.tsx` |
| `request_history` | select; + realtime | `requests/RequestTimeline.tsx`, `dashboard/RequestDetailSidebar.tsx` |
| `request_comments` | select/insert; + realtime | `requests/useComments.ts` |
| `notifications` | select/update `read_at`; + realtime | `notifications/*` |
| `profiles` (view) | select | `requests/RequestTimeline.tsx` |

## Postgres RPCs (`supabase.rpc(...)`)

| RPC | Signature | Used in |
|---|---|---|
| `assign_car_to_request` | `(p_request_id, p_car_id)` | `assignment/useAssignCar.ts` |
| `reassign_car` | `(p_request_id, p_new_car_id)` | `assignment/useAssignCar.ts` |
| `update_request_status` | `(p_request_id, p_new_status, p_notes)` | `requests/useUpdateStatus.ts` |
| `get_driver_users` | `()` | `cars/useCars.ts` |

All four confirmed defined in `supabase/migrations/…create_procedures.sql`
/ `…fix_missing_procedures.sql`.

## Edge Functions (`supabase.functions.invoke(...)`)

| Function | Used in | Purpose |
|---|---|---|
| `create-user` | `users/useUsers.ts`, `admin/CreateUserPage.tsx` | Admin-provisioned user creation |
| `list-users` | `users/useUsers.ts` | List all users |
| `update-user-role` | `users/useUsers.ts` | Change a user's role |
| `deactivate-user` | `users/useUsers.ts` | Deactivate a user account |

Backend also ships `on-outcome-set`, `on-request-assigned`,
`on-status-updated`, `set-mission-outcome`, `update-car-status` —
**not called from `web/`** (webhook- or `mobile/`-facing). See
`mobile/api-documentation.md`.

## Realtime Subscriptions (`.channel().on('postgres_changes')`)

10 subscriptions across 8 components:

| Table | Components |
|---|---|
| `requests` | `RequestsListPage`, `KanbanPage`, `dashboard/DashboardPage` |
| `request_comments` | `requests/useComments.ts` |
| `request_history` | `dashboard/RequestDetailSidebar.tsx` |
| `cars` | `dashboard/DashboardPage.tsx`, `cars/CarsPage.tsx` |
| `car_locations` | `dashboard/MapPanel.tsx` |
| `notifications` | `notifications/useNotifications.ts`, `notifications/useUnreadMessageCounts.ts` (filtered `user_id=eq.<id>`) |

## External APIs

- **Google Maps JS** (`@react-google-maps/api`) — `dashboard/{MapPanel,CarMarker,DestinationMarker}.tsx`, `shared/components/ui/AddressAutocompleteInput.tsx`.
- **Sentry** (`@sentry/react`) — initialized in `main.tsx`, `tracesSampleRate: 1.0`.
- **WhatsApp** — `wa.me` deep-link construction in `shared/utils/whatsapp.ts`.

## Contract Consistency

Cross-referenced against `supabase/migrations/` and `supabase/functions/`:
all tables, RPCs, and edge functions `web/` calls exist and match. No
dangling references found. As with `mobile/`, there is no compile-time
contract check between `web/` and the Supabase schema.
