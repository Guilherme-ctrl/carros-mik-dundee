# Code Structure — `mobile/`

> Reverse-engineered artifact. Scope: `mobile/` Flutter package. First RE pass, 2026-07-20.

## Package Organization

Single Flutter application package `carros_mik_dundee`, internally organized by **Clean Architecture + feature-first** layering under `lib/`.

```
mobile/
├── lib/
│   ├── main.dart                 # bootstrap: Sentry, Firebase, Supabase init, runApp
│   ├── app_module.dart           # flutter_modular root: global binds + route modules
│   ├── app_widget.dart           # real root widget (AppWidget), MaterialApp.router
│   ├── firebase_options.dart     # FlutterFire-generated config
│   ├── core/                     # cross-cutting foundation
│   │   ├── config/               # env-var config (String.fromEnvironment)
│   │   ├── design/               # colors, spacing, text styles, dark theme
│   │   ├── errors/               # Failure types, ErrorPage
│   │   └── services/             # LocationService, LocalNotificationService
│   ├── features/
│   │   ├── auth/                 # AuthModule, route /auth
│   │   ├── missions/             # MissionsModule, route /missions (largest feature)
│   │   ├── location/             # LocationModule (GPS use-cases over core service)
│   │   └── notifications/        # NotificationsModule, route /notifications
│   └── shared/                   # format_request_for_whatsapp, whatsapp_share_button
├── test/
│   └── widget_test.dart          # DEFAULT Flutter counter template — does NOT compile
├── android/  ios/  macos/  linux/  windows/  web/   # native scaffolds (android+ios real)
├── pubspec.yaml / pubspec.lock
├── analysis_options.yaml
└── .github/workflows/            # deploy-android.yml, deploy-ios.yml
```

## Per-Feature Layer Structure

Every feature follows the same strict split:

```
features/<feature>/
├── data/
│   ├── datasources/      # <x>_remote_datasource.dart → Supabase.instance.client
│   └── repositories/     # <x>_repository_impl.dart  (implements domain abstract repo)
├── domain/
│   ├── entities/         # Mission, Comment, ... (Equatable value objects)
│   ├── repositories/     # <x>_repository.dart (abstract)
│   └── usecases/         # one class per operation, returns Either<Failure, T>
└── presentation/
    ├── cubit/            # <x>_cubit.dart + <x>_state.dart (flutter_bloc)
    ├── pages/            # screen widgets
    └── widgets/          # feature-scoped widgets
```

### Feature sizing (from scan)

| Feature | Module | Route | Notable contents |
|---|---|---|---|
| `auth` | `AuthModule` | `/auth` | sign-in, session/role resolution, FCM token registration, splash + login pages |
| `missions` | `MissionsModule` | `/missions` | **largest**: cubit, ~9 widgets, entities `Mission` / `Comment`, status/outcome/comments/WhatsApp |
| `location` | `LocationModule` | (no route) | `StartLocationTracking`, `StopLocationTracking` use-cases wrapping core `LocationService` |
| `notifications` | `NotificationsModule` | `/notifications` | in-app list, unread badge, realtime subscription, mark-as-read; bound globally in `AppModule` |

## Dependency Injection & Routing (`flutter_modular`)

- `AppModule` (root) binds as **global singletons**: `LocationService`, `StartLocationTracking`, `StopLocationTracking`, `LocalNotificationService`, and the **full Notifications chain** (datasource → repository → 3 usecases → cubit — global so the missions-page badge can reach it).
- Route modules mounted: `AuthModule`, `MissionsModule`, `NotificationsModule`.
- Root redirect: `/` → `/auth/splash`.
- Binding chain per feature: `Cubit → UseCases → abstract Repository → Repository impl → Remote Datasource → Supabase.instance.client`.

## Code Patterns & Conventions

- **State management:** `flutter_bloc` Cubit per feature; states are `Equatable`.
- **Error handling:** `Either<Failure, T>` (`dartz`) at every use-case boundary; typed `Failure` subclasses in `core/errors`.
- **Entities:** immutable `Equatable` value objects; typed enums mirror DB string values (status, outcome).
- **Backend isolation:** only `*_remote_datasource.dart` files reference `Supabase.instance.client`.
- **Config:** compile-time `String.fromEnvironment` in `core/config` (no `.env`).
- **Theming:** centralized dark theme in `core/design` (colors, spacing, text styles), `google_fonts`.
- **Spec traceability:** inline comments reference spec/task IDs (e.g. `T10.16`, `T19.13`, `RN-10.2`).
- **Loading UX:** `shimmer` skeletons.

## File Classification

| Category | Examples |
|---|---|
| Bootstrap | `main.dart`, `app_module.dart`, `app_widget.dart`, `firebase_options.dart` |
| Cross-cutting | `core/config`, `core/design`, `core/errors`, `core/services` |
| Domain logic | `features/*/domain/{entities,usecases,repositories}` |
| Data access | `features/*/data/{datasources,repositories}` |
| UI | `features/*/presentation/{cubit,pages,widgets}` |
| Shared helpers | `shared/format_request_for_whatsapp.dart`, `shared/whatsapp_share_button.dart` |
| Tests | `test/widget_test.dart` (broken default template — see quality assessment) |
| CI | `.github/workflows/deploy-android.yml`, `deploy-ios.yml` |
| Native | `android/`, `ios/` (real); `macos/`, `linux/`, `windows/`, `web/` (default scaffolds) |

## Notable Structural Observations

- Desktop/web native folders are default Flutter scaffolds, not real targets.
- Duplicated `cars` lookup logic across `missions_remote_datasource` and `StartLocationTracking` (candidate for a shared use-case).
- `shared/` currently holds only WhatsApp-related helpers.
