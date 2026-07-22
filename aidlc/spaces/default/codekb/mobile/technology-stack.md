# Technology Stack — `mobile/`

> Reverse-engineered artifact. Scope: `mobile/` Flutter package. First RE pass, 2026-07-20.

## Platform & Language

| Item | Value |
|---|---|
| Framework | Flutter |
| Language | Dart |
| Dart SDK constraint | `^3.9.2` |
| Flutter (CI-pinned) | `3.35.4` stable |
| App name | `carros_mik_dundee` |
| App version | `1.0.0+4` (version `1.0.0`, build `4`) |
| Publish | `publish_to: 'none'` (private app, not pub.dev) |
| Target platforms | Android + iOS (real targets); macOS, Linux, Windows, Web scaffolds present but default/unused |

## Runtime Dependencies (from `pubspec.yaml`)

| Package | Version | Purpose |
|---|---|---|
| `flutter` | SDK | UI framework |
| `flutter_bloc` | `^8.1.6` | State management (Cubit) |
| `equatable` | `^2.0.5` | Value equality for states/entities |
| `flutter_modular` | `^6.3.4` | Dependency injection + modular routing |
| `supabase_flutter` | `^2.8.4` | Backend client (Auth, Postgres/PostgREST, Realtime, Edge Functions) |
| `geolocator` | `^13.0.2` | GPS position acquisition |
| `firebase_core` | `^3.6.0` | Firebase initialization |
| `firebase_messaging` | `^15.1.3` | Push notifications (FCM) |
| `flutter_local_notifications` | `^18.0.1` | Local/foreground notification display |
| `google_fonts` | `^6.2.1` | Typography |
| `shimmer` | `^3.0.0` | Loading skeletons |
| `sentry_flutter` | `^8.14.2` | Error monitoring / observability |
| `url_launcher` | `^6.3.1` | WhatsApp share / external links |
| `dartz` | `^0.10.1` | `Either<Failure, T>` functional error handling |
| `flutter_secure_storage` | `^9.2.4` | **Declared but unused** (dead dependency candidate) |
| `shared_preferences` | `^2.3.5` | Local key/value persistence |
| `intl` | `^0.20.2` | Date/number formatting, localization |
| `flutter_svg` | `^2.0.10+1` | SVG rendering |
| `google_maps_flutter` | `^2.10.0` | **Declared but unused** (dead dependency candidate) |
| `cupertino_icons` | `^1.0.8` | iOS-style icons |

## Dev Dependencies

| Package | Version | Purpose |
|---|---|---|
| `flutter_lints` | `^5.0.0` | Lint ruleset (stock) |

## Backend / External Services

| Service | Role |
|---|---|
| **Supabase** | Primary backend: Postgres (PostgREST), Auth, Realtime, Edge Functions. No app-owned REST/GraphQL server. |
| **Firebase Cloud Messaging** | Push notification transport; token registered into Supabase `push_tokens`. |
| **Sentry** | Error/crash monitoring (org `portal-solutions-b2`, project `flutter`). |
| **Google Maps API** | Key injected via `--dart-define` (`GOOGLE_MAPS_API_KEY`), though `google_maps_flutter` import currently unused. |
| **WhatsApp** | Outbound deep-link share via `url_launcher`. |

## Build Toolchains (native)

| Platform | Toolchain |
|---|---|
| Android | Gradle / Kotlin (`android/app/build.gradle(.kts)`) |
| iOS / macOS | Xcode (`ios/Runner.xcodeproj`) |
| Linux / Windows | CMake |
| Firebase | FlutterFire-generated `firebase_options.dart` |

## Build-Time Configuration

All secrets/config are injected at compile time via `--dart-define` (`String.fromEnvironment`), not committed `.env`:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `GOOGLE_MAPS_API_KEY`
- `SENTRY_DSN`
- `APP_VERSION`
- `BUILD_NUMBER`

## CI/CD

| Workflow | Trigger | Target |
|---|---|---|
| `.github/workflows/deploy-android.yml` | `workflow_dispatch` (manual only) | Google Play Internal Testing |
| `.github/workflows/deploy-ios.yml` | `workflow_dispatch` (manual only) | TestFlight (via `altool`, references `AuthKey_K44R29RA89.p8`) |

No `push`/`pull_request` triggers, no analyze/test/lint gate. See `code-quality-assessment.md`.
