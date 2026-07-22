# Component Inventory — `mobile/`

> Reverse-engineered artifact. Scope: `mobile/` Flutter package. First RE pass, 2026-07-20.

## Bootstrap / App Shell

| Component | Responsibility | Depends on |
|---|---|---|
| `main.dart` | App entrypoint: initializes Sentry, Firebase, Supabase, then `runApp` | `firebase_options.dart`, Sentry, Supabase SDK |
| `app_module.dart` | Root `flutter_modular` module: binds global singletons, mounts route modules | `AuthModule`, `MissionsModule`, `NotificationsModule`, `LocationService`, `LocalNotificationService` |
| `app_widget.dart` | Real root widget (`AppWidget`), `MaterialApp.router` | `core/design` theme |
| `firebase_options.dart` | FlutterFire-generated platform config | — |

## Core (cross-cutting)

| Component | Responsibility |
|---|---|
| `core/config/` | Compile-time env config via `String.fromEnvironment` (`SUPABASE_URL`, `SUPABASE_ANON_KEY`, `GOOGLE_MAPS_API_KEY`, `SENTRY_DSN`, `APP_VERSION`, `BUILD_NUMBER`) |
| `core/design/` | Colors, spacing, text styles, dark theme |
| `core/errors/` | `Failure` type hierarchy; `ErrorPage` widget |
| `core/services/LocationService` | Low-level GPS access wrapper (`geolocator`) |
| `core/services/LocalNotificationService` | Local/foreground notification display |

## Feature: `auth`

| Component | Responsibility | Depends on |
|---|---|---|
| `AuthModule` | Route module for `/auth` | flutter_modular |
| `auth_remote_datasource.dart` | Supabase Auth calls | `Supabase.instance.client.auth` |
| `SignInWithEmail`, `SignOut`, `GetCurrentSession`, `UpdatePushToken` | Use cases | abstract auth repository |
| `AuthCubit` | Presentation state machine: `checkSession`, `signIn`, `signOut`, `_setupPushNotifications` (FCM permission, token registration, refresh listener) | `StartLocationTracking`/`StopLocationTracking` (via `Modular.get`), `UpdatePushToken`, Sentry |
| `UserSession` (entity) | `{id, email, role}` | — |

## Feature: `missions` (largest feature)

| Component | Responsibility |
|---|---|
| `MissionsModule` | Route module for `/missions` |
| `missions_remote_datasource.dart` | Table access: `requests`, `request_comments`; RPC `update_request_status`; realtime channels |
| `Mission` (entity) | Mission/request domain object; `MissionStatus` and `RequestOutcome` enums with DB string mapping, `isActive`/`isTerminal`/`nextDriverStatus`/`actionLabel` business logic (RN-10.2, RN-10.3) |
| `Comment` (entity) | Mission comment/chat entry |
| Mission cubit + ~9 widgets | Mission list, detail, status-transition actions, comments panel, outcome recording |
| `format_request_for_whatsapp.dart` (shared) | Formats a `Mission` into a WhatsApp share message |
| `whatsapp_share_button.dart` (shared) | Share-button widget using `url_launcher` |

## Feature: `location`

| Component | Responsibility | Depends on |
|---|---|---|
| `LocationModule` | DI module (no route) | — |
| `StartLocationTracking` | Starts periodic GPS upload; resolves driver's car (uncached `cars` lookup, duplicated from missions datasource); calls `debug_auth_uid()` (debt); `upsert_car_location` RPC | `core/services/LocationService`, Supabase |
| `StopLocationTracking` | Stops tracking | `core/services/LocationService` |

## Feature: `notifications`

| Component | Responsibility |
|---|---|
| `NotificationsModule` | Route module for `/notifications`, bound globally in `AppModule` |
| Notifications datasource → repository → 3 use cases → cubit | List, realtime subscribe, mark-as-read against `notifications` table |
| `AppNotification` (entity) | `{id, requestId?, type, title, body, readAt?, createdAt}`, `isUnread` getter |

## Shared

| Component | Responsibility |
|---|---|
| `shared/format_request_for_whatsapp.dart` | Mission → WhatsApp text formatting |
| `shared/whatsapp_share_button.dart` | Reusable share-button widget |

## Component Dependency Notes

- Every feature's dependency chain is uniform: `Cubit → UseCases → abstract Repository → Repository impl → Remote Datasource → Supabase.instance.client`.
- `NotificationsModule`'s cubit is the only one bound **globally** (not scoped to its route) so the missions page's unread badge can reach it.
- `StartLocationTracking`/`StopLocationTracking` are invoked from `AuthCubit` (on session start/end), coupling the location feature's lifecycle to auth rather than to the missions feature.
