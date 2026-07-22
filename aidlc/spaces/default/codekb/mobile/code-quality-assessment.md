# Code Quality Assessment — `mobile/`

> Reverse-engineered artifact. Scope: `mobile/` Flutter package. First RE pass, 2026-07-20.

## 🔴 CRITICAL — Real Apple private key sitting unprotected in the workspace

The workspace root (sibling to `mobile/`, at
`/Users/soares/dev/carros-mik-dundee/AuthKey_K44R29RA89.p8`) contains a
**real Apple/App Store Connect private key** — a 257-byte EC private key
(`-----BEGIN PRIVATE KEY-----`), the same key `deploy-ios.yml` references
for `xcrun altool --apiKey K44R29RA89 --apiIssuer …` uploads to TestFlight.

Verified independently:
- The file is **untracked** in git (not in `git ls-files`).
- `git check-ignore -v AuthKey_K44R29RA89.p8` exits **1 (not ignored)** —
  there is **no `.gitignore` rule anywhere in the workspace** that covers
  it or `*.p8` files generally.

**Impact:** a routine `git add -A` / `git add .` — something any contributor
could run without thinking — would commit a live App Store Connect signing
key to history. Once committed, rotating the key is not enough; the repo
history itself is compromised (or a full history rewrite is required).

**Remediation (required, not optional):**
1. Move the `.p8` out of the repo entirely — store it in the CI secret
   store (GitHub Actions secret) or a secrets manager, referenced the same
   way the workflow already handles other credentials (see `deploy-android.yml`'s
   use of GH Secrets for `google-services.json`).
2. Add `*.p8` to the workspace root `.gitignore` regardless, as defense in
   depth.
3. If this key was ever staged or committed in any branch, rotate it in
   App Store Connect and purge it from history.

## Test Coverage — Effectively Zero

- `test/` contains a single file, `test/widget_test.dart` — the
  **unmodified default Flutter counter-app template**. It imports and
  pumps `MyApp()`, a class that does not exist in this codebase (the real
  root widget is `AppWidget`), and asserts on a counter that has no
  equivalent in the app. **This test cannot compile against the current
  code** — `flutter test` fails outright.
- No `mockito`, `bloc_test`, or `integration_test` dependencies. No
  coverage tooling or `coverage/` configuration.
- **Assessment:** 0% real coverage. This directly violates the org
  testing posture (80% line-coverage floor for `feature`/`mvp` scope) —
  see `aidlc/spaces/default/memory/org.md` § Testing Posture.

## Linting

- `flutter_lints ^5.0.0` via `analysis_options.yaml`, stock ruleset, no
  custom rules added or relaxed.
- **Not run in CI** — neither GitHub Actions workflow invokes
  `flutter analyze`.

## CI/CD

Two workflows, both `.github/workflows/`:

| Workflow | Trigger | What it does | Gate? |
|---|---|---|---|
| `deploy-android.yml` | `workflow_dispatch` only | Build AAB (obfuscated, split-debug-info), upload Sentry symbols, ship to Play Internal Testing | None |
| `deploy-ios.yml` | `workflow_dispatch` only | Import cert/profile, build IPA (obfuscated), upload dSYMs to Sentry, upload to TestFlight via `altool` | None |

Neither pipeline runs on `push`/`pull_request`, and neither runs
`flutter analyze` or `flutter test` before shipping. **Nothing in CI
prevents a broken build, a failing lint, or (per the above) a non-compiling
test file from being deployed.**

## Documentation

- `README.md` present but minimal (16 lines) — no architecture notes, no
  setup beyond the basics.
- Inline code comments are a genuine strength: datasources and services
  carry meaningful rationale comments (Realtime `REPLICA IDENTITY FULL`
  limitation, APNs-before-FCM token-fetch ordering, per-user cache key
  scheme) and reference spec/task IDs (`T10.16`, `T19.13`, `RN-10.2`),
  which materially aids traceability back to requirements.
- No dartdoc API documentation.

## Architecture Consistency

Strong and uniform: Clean Architecture layering is followed without
deviation across all four features; the `Either<Failure, T>` error
boundary is applied consistently; entities use `fromMap` factories with
explicit snake_case → camelCase mapping and typed enums that mirror the
DB's string vocabulary. This is a clean, maintainable base to build on.

## Observability

Mature: global `FlutterError.onError` + `PlatformDispatcher.onError`
hooks, `SentryNavigatorObserver`, and breadcrumbs on the GPS/FCM/location
flows with scoped tags/contexts on captured exceptions.

## Technical Debt Signals (ranked)

| # | Signal | Severity | Location |
|---|---|---|---|
| 1 | Broken/placeholder test suite — won't compile, zero effective coverage | High | `test/widget_test.dart` |
| 2 | `debug_auth_uid()` debug RPC left in the production location-tracking path | Medium | `start_location_tracking.dart:30` |
| 3 | 12 `print()` calls suppressed with `// ignore: avoid_print`, some logging lat/lng/user email | Medium | `location_service.dart`, `start_location_tracking.dart` |
| 4 | PII (email, truncated FCM token, GPS coords) in breadcrumbs/stdout | Low–Medium | auth/location flows |
| 5 | Duplicated, divergent `cars` lookup (cached vs. uncached) | Low | `missions_remote_datasource.dart` vs `start_location_tracking.dart` |
| 6 | Declared-but-unused dependencies: `google_maps_flutter`, `flutter_secure_storage` | Low | `pubspec.yaml` |
| 7 | Firebase config keys (`apiKey`/`appId`/`projectId`) committed in-repo, inconsistent with the `--dart-define` pattern used elsewhere (standard FlutterFire practice, not a true secret) | Low | `firebase_options.dart` |
| 8 | CI has no quality gate (manual-dispatch-only, no analyze/test step) | Medium | `.github/workflows/` |
| 9 | Coarse realtime subscription on ALL `requests` changes, no server-side filter | Low (by-design, documented) | `missions_remote_datasource.dart` |
| 10 | Empty FCM background handler, relies on Realtime resync | Low (by-design) | push setup |

## Summary Verdict

Architecturally sound and consistently applied, with mature observability —
but shipped with **zero working test coverage**, **no CI quality gate**, and
one **critical, unmitigated secret-exposure risk** (the unignored `.p8`
signing key) that should be remediated before any further deploy activity.
