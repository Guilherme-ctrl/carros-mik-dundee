# Technology Stack — Carros Mik Dundee

> Reverse-engineered artifact. Adapted pass, 2026-07-22. Straight path-adaptation of the prior full pass — the tech stack did not change in the restructuring.

## `apps/flutter_app/` (was `mobile/`)

| Item | Value |
|---|---|
| Framework / language | Flutter / Dart |
| Dart SDK constraint | `^3.9.2` |
| Flutter (CI-pinned) | `3.35.4` stable |
| App name / version | `carros_mik_dundee` / `1.0.0+4`, `publish_to: none` |
| Real targets | Android + iOS (macOS/Linux/Windows/Web are default scaffolds) |

**Runtime deps (from `pubspec.yaml`):** `flutter_bloc ^8.1.6`, `equatable ^2.0.5`, `flutter_modular ^6.3.4`, `supabase_flutter ^2.8.4`, `geolocator ^13.0.2`, `firebase_core ^3.6.0`, `firebase_messaging ^15.1.3`, `flutter_local_notifications ^18.0.1`, `google_fonts ^6.2.1`, `shimmer ^3.0.0`, `sentry_flutter ^8.14.2`, `url_launcher ^6.3.1`, `dartz ^0.10.1`, `shared_preferences ^2.3.5`, `intl ^0.20.2`, `flutter_svg ^2.0.10+1`, `cupertino_icons ^1.0.8`. **Declared-but-unused:** `flutter_secure_storage ^9.2.4`, `google_maps_flutter ^2.10.0`.
**Dev deps:** `flutter_lints ^5.0.0` (stock).
**Build-time config (`--dart-define`):** `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `GOOGLE_MAPS_API_KEY`, `SENTRY_DSN`, `APP_VERSION`, `BUILD_NUMBER`.

## `apps/web_app/` (was `web/`)

| Item | Value |
|---|---|
| Framework / language | React (SPA) / TypeScript |
| Build tool / package mgr | Vite / npm |
| Deploy target | Vercel (git-integration; `vercel.json` SPA rewrites) |

**Runtime deps:** `react ^19.2.6`, `react-dom ^19.2.6`, `react-router-dom ^7.17.0`, `zustand ^5.0.14` (auth only), `@supabase/supabase-js ^2.108.2`, `@react-google-maps/api ^2.20.8`, `@sentry/react ^10.58.0`, `react-hot-toast ^2.6.0`, `date-fns ^4.4.0`, `tailwindcss ^4.3.1` (+ `@tailwindcss/vite`). **Declared-but-unused:** `@tanstack/react-query ^5.101.0`.
**Dev/build tooling:** `vite ^8.0.12`, `typescript ~6.0.2`, `eslint ^10.3.0`, `typescript-eslint ^8.59.2`, `eslint-plugin-react-hooks ^7.1.1`, `eslint-plugin-react-refresh ^0.5.2`, `@types/node ^24`, `@vitejs/plugin-react`.
> Several majors run ahead of typical current-release lines (React 19.2, Vite 8, TypeScript 6, ESLint 10) — worth confirming pinning intent with the team; flagged, not assumed.
**Build-time config (`import.meta.env`, from `.env.local`, documented in `.env.example`):** `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`, `VITE_SUPABASE_SERVICE_ROLE_KEY` (see quality assessment — should not exist client-side), `VITE_GOOGLE_MAPS_API_KEY`, `VITE_SENTRY_DSN`.

## Shared backend & external services

**Supabase** (Postgres/PostgREST, Auth, Realtime, Edge Functions) — the only backend, shared by both apps. **Firebase Cloud Messaging** — push transport (mobile), token in `push_tokens`. **Sentry** — org `portal-solutions-b2` (project `flutter` for mobile; `@sentry/react` for web). **Google Maps** — live map + autocomplete (web); key defined but unused in mobile. **WhatsApp** (`wa.me` / `url_launcher`) — outbound field comms. **Google Play** + **Apple App Store Connect / TestFlight** — mobile deploy targets. **Vercel** — web hosting.

## CI/CD (see `architecture.md` § CI/CD Architecture and `code-quality-assessment.md`)

| Workflow | Trigger | Target | State |
|---|---|---|---|
| `deploy-android.yml` | `workflow_dispatch` | Play Internal Testing | Present but **undiscoverable** (nested under `apps/flutter_app/.github/`) |
| `deploy-ios.yml` | `workflow_dispatch` | TestFlight (`altool`) | Present but **undiscoverable** (same) |

No `push`/`pull_request` triggers, no analyze/test/lint gate. Web deploys via Vercel git-integration (no in-repo workflow). Supabase has no pipeline (manual CLI).
