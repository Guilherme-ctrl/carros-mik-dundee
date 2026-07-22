# Dependencies — Carros Mik Dundee

> Reverse-engineered artifact. Adapted pass, 2026-07-22. Brief; path-adapted from the prior full pass. Full versioned tables in `technology-stack.md`.

## Per-app dependency roles (unchanged)

- **`apps/flutter_app/`** — backend client `supabase_flutter` (sole data layer); state `flutter_bloc`+`equatable`; DI/routing `flutter_modular`; device/OS `geolocator`, `firebase_core`+`firebase_messaging`, `flutter_local_notifications`, `url_launcher`; observability `sentry_flutter`; error handling `dartz`; persistence `shared_preferences`. **Dead-dependency candidates:** `flutter_secure_storage`, `google_maps_flutter` (declared, zero imports).
- **`apps/web_app/`** — backend client `@supabase/supabase-js` (sole data layer); routing `react-router-dom`; state `zustand` (auth only); maps `@react-google-maps/api`; observability `@sentry/react`; UX `react-hot-toast`, `date-fns`, `tailwindcss`. **Dead-dependency candidate:** `@tanstack/react-query` (installed, entirely unused).

## Cross-app coupling

The two apps share **zero code** — no shared package/library. `packages/contracts/` is documentation of the coupling surface, not shared code. They are coupled only through the **Supabase schema contract**:

| Surface | flutter_app | web_app |
|---|---|---|
| Tables | `user_roles`, `push_tokens`, `cars`, `requests`, `request_comments`, `notifications` | `requests`, `cars`, `car_locations`, `leaders`, `user_roles`, `request_history`, `request_comments`, `notifications`, `profiles` (view) |
| RPCs | `update_request_status`, `upsert_car_location`, `debug_auth_uid` | `assign_car_to_request`, `reassign_car`, `update_request_status`, `get_driver_users` |
| Edge fns | `set-mission-outcome` | `create-user`, `list-users`, `update-user-role`, `deactivate-user` |
| Realtime | `requests`, `request_comments`, `notifications` | `requests`, `cars`, `car_locations`, `request_comments`, `notifications` |

`requests`, `request_comments`, `notifications`, and `update_request_status` are the primary overlap — both apps drive and observe the same mission/request lifecycle. **No compile-time contract check** exists between the apps and the schema; a migration or RPC-signature change must be manually verified against both apps (now aided by `packages/contracts/supabase-surface.md`).

## External-service coupling

Supabase (hard dependency, only backend); FCM (mobile push); Sentry (both, live DSN); Google Maps (web live map, key should be referrer-restricted); WhatsApp `wa.me` (outbound only); Google Play + App Store Connect/TestFlight (mobile deploy); Vercel (web deploy).

## Risk notes (carry-forward)

- No lockfile/dependency-drift automation in CI (no Renovate/Dependabot, no `flutter pub get --check`).
- Web majors run ahead of typical release lines (React 19.2, Vite 8, TS 6, ESLint 10) — confirm pinning intent.
- Third-party SaaS credentials (Firebase, Sentry, Google Maps, deploy keys) are live in this project — see `code-quality-assessment.md` for secret-handling status.
