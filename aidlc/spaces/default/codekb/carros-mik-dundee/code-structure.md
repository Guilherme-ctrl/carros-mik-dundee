# Code Structure — Carros Mik Dundee

> Reverse-engineered artifact. Adapted pass, 2026-07-22. Path-adapted from the `260720-codebase-mapping` pass (`mobile/`→`apps/flutter_app/`, `web/`→`apps/web_app/`); internal structure of each app is unchanged.

## Repository Layout (post-restructuring)

```
carros-mik-dundee/
├── .github/workflows/          # ← does NOT exist yet; this bugfix creates it (moves the two Flutter workflows here)
├── apps/
│   ├── flutter_app/            # was mobile/ — Flutter driver app
│   │   ├── lib/                # main.dart, app_module.dart, app_widget.dart, firebase_options.dart, core/, features/, shared/
│   │   ├── test/               # widget_test.dart (broken default template — see quality assessment)
│   │   ├── android/  ios/      # real native targets (macos/linux/windows/web are default scaffolds)
│   │   ├── pubspec.yaml / pubspec.lock / analysis_options.yaml
│   │   └── .github/workflows/  # deploy-android.yml, deploy-ios.yml ← CURRENTLY HERE (undiscoverable); this fix moves them to repo root
│   └── web_app/                # was web/ — React+Vite operator console
│       ├── src/                # main.tsx, App.tsx, index.css, lib/supabase.ts, features/, shared/
│       ├── package.json / vite.config.ts / tsconfig*.json / eslint.config.js / vercel.json
│       └── index.html / .env.example
├── packages/
│   └── contracts/              # README.md + supabase-surface.md (shared Supabase contract docs)
├── supabase/                   # migrations, seed, edge functions (shared backend)
├── docs/                       # adr/, architecture/, product/, specs/, steering/, runbook.md, build-and-release.md
└── README.md
```

Note: the root-level duplicate stale `web/` copy flagged in the prior pass is **gone** — the restructuring resolved it (`apps/web_app/` is now the single canonical web tree).

## `apps/flutter_app/` — internal structure (unchanged)

**Clean Architecture + feature-first** under `lib/`. Each `features/<feature>/` splits into `data/` (`datasources/*_remote_datasource.dart`, `repositories/*_repository_impl.dart`), `domain/` (`entities/`, `repositories/` abstract, `usecases/` returning `Either<Failure, T>`), and `presentation/` (`cubit/`, `pages/`, `widgets/`). Features: `auth`, `missions` (largest), `location` (no route), `notifications` (bound globally in `AppModule`). `core/` holds config (`String.fromEnvironment`), design/theme, `Failure` types, and `LocationService`/`LocalNotificationService`. `shared/` holds the WhatsApp formatting + share-button helpers. DI/routing via `flutter_modular`. Only `*_remote_datasource.dart` reference `Supabase.instance.client`.

## `apps/web_app/` — internal structure (unchanged)

Feature-sliced under `src/`. Each `features/<name>/` mixes page components, `use<Resource>.ts` hooks (which own Supabase access + realtime for that feature), and feature-scoped subcomponents — no strict data/domain/presentation split. Features: `auth`, `admin`, `users`, `leaders`, `cars`, `requests` (largest, ~18 files), `assignment`, `dashboard` (~14 files), `notifications`. `shared/` holds `AppShell`, `ProtectedRoute`/`RoleRoute`, `ErrorBoundary`, WhatsApp/Phone components, `ui/` primitives, and formatting utils. All Supabase access flows through the single `src/lib/supabase.ts` client singleton. Tailwind v4 (CSS-first config in `index.css`).

## Carry-forward structural observations

- Flutter: duplicated `cars` lookup across `missions_remote_datasource` and `StartLocationTracking`; desktop/web native folders are default scaffolds, not real targets.
- Web: two `RequestDetailSidebar.tsx` (dashboard + requests) and per-feature status-badge duplication remain consolidation candidates.
