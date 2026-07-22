# Component Inventory — Carros Mik Dundee

> Reverse-engineered artifact. Adapted pass, 2026-07-22. Path-adapted and condensed from the prior full pass; component substance unchanged.

## `apps/flutter_app/` (was `mobile/`)

**Bootstrap/shell:** `main.dart` (init Sentry, Firebase, Supabase → `runApp`), `app_module.dart` (flutter_modular root: global binds + route modules), `app_widget.dart` (`AppWidget`, `MaterialApp.router`), `firebase_options.dart`.

**Core:** `core/config` (compile-time env via `String.fromEnvironment`), `core/design` (dark theme), `core/errors` (`Failure` hierarchy, `ErrorPage`), `core/services` (`LocationService`, `LocalNotificationService`).

**Features (each: datasource → repository → use-cases → cubit):**
- `auth` — `/auth`; sign-in, session/role resolution, FCM token registration; `UserSession` entity.
- `missions` — `/missions`, largest; `requests`/`request_comments` access, `update_request_status` RPC, realtime, comments, WhatsApp share; `Mission` + `Comment` entities, `MissionStatus`/`RequestOutcome` enums with business logic (RN-10.2/10.3).
- `location` — no route; `StartLocationTracking`/`StopLocationTracking` over `LocationService`; resolves driver's car, `upsert_car_location` RPC. Invoked from `AuthCubit`.
- `notifications` — `/notifications`, cubit bound **globally** in `AppModule` so the missions-page unread badge can reach it; `AppNotification` entity.

**Shared:** `format_request_for_whatsapp.dart`, `whatsapp_share_button.dart`.

**CI:** `deploy-android.yml`, `deploy-ios.yml` — currently under `apps/flutter_app/.github/workflows/` (undiscoverable; this bugfix relocates them to the repo root).

## `apps/web_app/` (was `web/`)

**Bootstrap/shell:** `main.tsx` (`Sentry.init`, mount `<App/>`), `App.tsx` (routes, role-gated wrappers `AdminRoute`/`DashboardRoute`/`CentralRoute`, `Toaster`, `NotificationsWatcher`), `lib/supabase.ts` (client singleton).

**Features (each: page components + `use<Resource>.ts` hook owning Supabase access/realtime):**
- `auth` — `LoginPage`, `AuthProvider`, `useAuth` (zustand: session + role).
- `admin` — `CreateUserPage` (calls `create-user` edge fn).
- `users` — `UsersPage`, `useUsers.ts` (list/create/role/deactivate via edge fns), CRUD modals.
- `leaders` — `LeadersPage`, `useLeaders.ts`, `LeaderFormModal`, `StatusBadge`.
- `cars` — `CarsPage`, `useCars.ts` (+ `get_driver_users` RPC), `CarFormModal`, `CarStatusBadge`.
- `requests` — core, largest; `RequestsListPage`, `KanbanPage`, `NewRequestPage`, `RequestDetailSidebar`, `RequestTimeline`, `CommentsPanel`/`useComments.ts`, `useRequests.ts`, `useUpdateStatus.ts`, `RequestStatusBadge`.
- `assignment` — `useAssignCar.ts` (`assign_car_to_request`/`reassign_car`), assignment modal.
- `dashboard` — live ops; `DashboardPage`, `MapPanel`/`CarMarker`/`DestinationMarker`, `useCarLocations.ts`, `RequestsPanel`/`CarsPanel`, a second `RequestDetailSidebar` (dup).
- `notifications` — `useNotifications.ts`, `useUnreadMessageCounts.ts`, mark-as-read service.

**Shared:** `AppShell`, `ProtectedRoute`, `RoleRoute`, `ErrorBoundary`, `WhatsAppContactButton`, `PhoneInput`, `ui/{Button,Input,Card,AddressAutocompleteInput}`, `utils/{whatsapp,phone,cn}`, `lib/formatRequestForWhatsApp`.

## `packages/contracts/`

`README.md` + `supabase-surface.md` — documents the shared Supabase surface both apps consume (see `api-documentation.md`).

## Cross-component notes (carry-forward)

- Flutter: uniform `Cubit → UseCases → abstract Repository → impl → Remote Datasource → Supabase.instance.client` chain; only `NotificationsModule`'s cubit is global-scoped.
- Web: each feature's `use<Resource>.ts` hook is the single Supabase contact point; role-gating duplicated as three inline wrappers in `App.tsx` (minor consolidation opportunity).
