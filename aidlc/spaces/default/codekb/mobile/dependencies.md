# Dependencies — `mobile/`

> Reverse-engineered artifact. Scope: `mobile/` Flutter package. First RE pass, 2026-07-20.

## External Dependencies (runtime)

See `technology-stack.md` for the full versioned table. Summary by role:

- **Backend client**: `supabase_flutter` — the sole data-access layer (Postgres, Auth, Realtime, Edge Functions).
- **State management**: `flutter_bloc` (Cubit) + `equatable`.
- **DI/routing**: `flutter_modular`.
- **Device/OS integration**: `geolocator` (GPS), `firebase_core` + `firebase_messaging` (push), `flutter_local_notifications`, `url_launcher` (WhatsApp/maps deep links).
- **Observability**: `sentry_flutter`.
- **UI/UX**: `google_fonts`, `flutter_svg`, `shimmer`.
- **Error handling**: `dartz` (`Either<Failure, T>`).
- **Persistence**: `shared_preferences` (per-user cache key), `flutter_secure_storage` (declared, **no imports found** — dead-dependency candidate).
- **Formatting**: `intl`.
- **Unused/dead-dependency candidates**: `flutter_secure_storage`, `google_maps_flutter` (both declared in `pubspec.yaml` with zero imports in `lib/`; `google_maps_flutter`'s presence plus the `GOOGLE_MAPS_API_KEY` define suggests the map view was scoped to `web/` only).

## External Services

| Service | Coupling |
|---|---|
| Supabase (Postgres, Auth, Realtime, Edge Functions) | Hard dependency — the only backend |
| Firebase Cloud Messaging | Push transport; token stored in Supabase `push_tokens` |
| Sentry | Error/crash reporting, org `portal-solutions-b2`, project `flutter` |
| Google Maps API | Key defined at build time; **not currently used** (no `google_maps_flutter` imports) |
| WhatsApp (`wa.me` deep links) | Outbound only, via `url_launcher` |
| Apple App Store Connect | iOS deploy pipeline authenticates via `AuthKey_K44R29RA89.p8` — see **critical finding** in `code-quality-assessment.md` |
| Google Play | Android deploy pipeline (`r0adkll/upload-google-play`) |

## Internal Cross-Package Dependencies

`mobile/` and `web/` (siblings in this workspace) share **zero code** —
there is no shared package/library between them. They are coupled only
through the **Supabase schema contract**:

| Shared surface | mobile/ | web/ |
|---|---|---|
| Tables | `user_roles`, `push_tokens`, `cars`, `requests`, `request_comments`, `notifications` | `requests`, `user_roles`, `leaders`, `cars`, `car_locations`, `request_history`, `request_comments`, `notifications`, `profiles` (view) |
| RPCs | `update_request_status`, `upsert_car_location`, `debug_auth_uid` | `assign_car_to_request`, `reassign_car`, `update_request_status`, `get_driver_users` |
| Edge functions | `set-mission-outcome` | `create-user`, `list-users`, `update-user-role`, `deactivate-user` |
| Realtime tables | `requests`, `request_comments`, `notifications` | `requests`, `cars`, `car_locations`, `request_comments`, `notifications` |

`update_request_status` and the `requests`/`request_comments`/`notifications`
tables and realtime channels are the primary overlap — both clients drive
and observe the same mission/request lifecycle. There is no compile-time
check that a Supabase migration keeps both clients' expectations intact;
a schema or RPC-signature change must be manually verified against both
repos.

## Dependency Risk Notes

- No `pubspec.lock` drift check in CI (no `flutter pub get --check` / renovate-style bot observed).
- Firebase, Sentry, and Google Maps are all third-party SaaS with live credentials in this project (see `code-quality-assessment.md` for the two flagged secret-handling findings).
