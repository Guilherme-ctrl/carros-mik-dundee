# Architecture — Carros Mik Dundee

> Reverse-engineered artifact. Adapted pass, 2026-07-22 (intent `260722-fix-ci-workflow-discover`), building on the full `260720-codebase-mapping` pass. Application-architecture sections are path-adapted from the prior pass (substance unchanged); the **CI/CD Architecture** section is authored fresh for this bugfix and is the deep section.

## System Overview

Two front-end clients over one shared backend:

- **`apps/flutter_app/`** (was `mobile/`) — Flutter driver app. **Clean Architecture + feature-first modular monolith**: each feature (`auth`, `missions`, `location`, `notifications`) splits into strict `data → domain → presentation` layers with dependencies pointing inward; `flutter_modular` for DI/routing; every use-case returns `Either<Failure, T>` (`dartz`). `Supabase.instance.client` is reached only from remote datasources.
- **`apps/web_app/`** (was `web/`) — React + Vite SPA operator console. **Feature-sliced, hook-centric**: each feature owns `use<Resource>.ts` hooks that wrap Supabase access (select/insert/update/RPC/realtime) directly — no domain/repository layer. Only auth/session state lives in a client store (`zustand`); all domain data is fetched live and refreshed by realtime subscriptions.
- **`supabase/`** — Postgres + Auth + Realtime + Edge Functions. Single source of truth. Cross-entity operations (e.g. `found` outcome = status change + car release + history) run atomically in edge functions, not client-side.
- **`packages/contracts/`** — Documentation package (`supabase-surface.md`) capturing the tables/RPCs/edge functions both apps depend on. This is the now-authoritative cross-app API contract reference (see `api-documentation.md`).

The two apps share **zero code**; they are coupled only through the Supabase schema contract. There is no compile-time check that a migration keeps both clients' expectations intact — a schema/RPC-signature change surfaces only at runtime.

## Component Relationships

```mermaid
graph TD
    subgraph apps
      Flutter[apps/flutter_app<br/>Flutter · Clean Arch]
      Web[apps/web_app<br/>React+Vite · hooks]
    end
    Contracts[packages/contracts<br/>supabase-surface.md]
    Supa[(supabase/<br/>Postgres · Auth · Realtime · Edge Functions)]

    Flutter --> Supa
    Web --> Supa
    Flutter -.documented by.-> Contracts
    Web -.documented by.-> Contracts
    Contracts -.describes.-> Supa

    Flutter --> FCM[Firebase Cloud Messaging]
    Flutter --> SentryF[Sentry · project flutter]
    Web --> Maps[Google Maps JS]
    Web --> SentryW[Sentry · react]
    Flutter --> WA[WhatsApp wa.me]
    Web --> WA
```

Text fallback: both apps talk directly to the shared Supabase backend; `packages/contracts` documents (does not mediate) that shared surface. The Flutter app additionally integrates FCM (push) and Sentry; the web app integrates Google Maps and Sentry; both use WhatsApp deep links.

## Data Flow (unchanged in substance)

- **Reads:** Supabase Postgres → PostgREST `.from()` selects (in Flutter remote datasources / web hooks) → mapped to entities/state → rendered.
- **Realtime:** Supabase channels push `postgres_changes` → datasource re-fetches (Flutter) or hook re-fetches/patches (web) → UI refreshes. No central cache.
- **Governed writes:** status transitions and car assignment go through RPCs; privileged user management goes through Edge Functions; the browser/app never performs raw privileged writes.
- **Mobile-specific:** FCM token → `push_tokens`; GPS → periodic `upsert_car_location` RPC; `found` outcome → `set-mission-outcome` edge function (atomic).

For the detailed per-app interaction/sequence diagrams (login/role resolution, mission lifecycle, assignment, dashboard, user provisioning), the prior-pass diagrams remain accurate — only the `mobile/`→`apps/flutter_app/` and `web/`→`apps/web_app/` path prefixes change.

---

## CI/CD Architecture (deep — this bugfix's target)

### Current topology and the discovery bug

The Flutter app ships two GitHub Actions workflows:

| Workflow | Trigger | Runner | Target |
|---|---|---|---|
| `deploy-android.yml` (66 lines) | `workflow_dispatch` only | `ubuntu-latest` | Google Play Internal Testing |
| `deploy-ios.yml` (86 lines) | `workflow_dispatch` only | `macos-latest` | TestFlight (via `xcrun altool`) |

They currently live at **`apps/flutter_app/.github/workflows/`**. There is **no repo-root `.github/` directory** (verified: `ls .github` → not found).

**The bug:** GitHub Actions only discovers workflow files under a **repository-root** `.github/workflows/` directory. A `.github/workflows/` nested inside a subdirectory (`apps/flutter_app/`) is invisible to Actions. So after the `mobile/` → `apps/flutter_app/` restructuring, **both deploy workflows silently stopped being registered** — they cannot be triggered from the Actions UI at all. This is the defect intent `260722-fix-ci-workflow-discover` fixes.

`apps/web_app/` deploys via **Vercel git-integration** (no GitHub Actions workflow), so it is unaffected by this bug and out of scope for the fix. `supabase/` has no pipeline (manual CLI push), also unaffected.

### Why moving the files is not sufficient by itself

Both workflows were authored assuming the **repository root == the Flutter package root** (the old `mobile/` layout, where `.github/` and `pubspec.yaml` were siblings). Every `run:` command (`flutter pub get`, `flutter build`, keystore/cert decode, Sentry upload) assumes the current working directory is already the Flutter package. Neither workflow declares any `defaults.run.working-directory` or per-step `working-directory`.

When the files move to the repo-root `.github/workflows/`, GitHub Actions runs them with CWD = `GITHUB_WORKSPACE` (repo root), where `pubspec.yaml` now lives at `apps/flutter_app/pubspec.yaml`, not `./pubspec.yaml`. Every relative path would resolve against the wrong directory. So the move must be paired with a working-directory fix.

### Path-resolution analysis (per surface)

- **`run:` steps** — covered by a single job-level `defaults.run.working-directory: apps/flutter_app`. This reaches all shell steps: `flutter pub get`, keystore/`google-services.json` decode (`android/app/...`), `flutter build appbundle|ipa --split-debug-info=./debug_info*`, Sentry symbol/dSYM upload (`debug_info_android/`, `build/ios/archive/Runner.xcarchive/dSYMs/`), and the iOS TestFlight `altool -f build/ios/ipa/*.ipa` step.
- **Home-relative / `$RUNNER_TEMP` paths (iOS)** — the certificate import, provisioning-profile install, and the App Store Connect key reconstruction into `~/.appstoreconnect/private_keys/` are anchored to `$RUNNER_TEMP` or `$HOME`, **not** CWD, so they are unaffected by the working-directory change either way. No change needed.
- **Action `with:` inputs (the one exception)** — the Android `r0adkll/upload-google-play@v1` step passes `releaseFiles: build/app/outputs/bundle/release/app-release.aab` as a `with:` input to a `uses:` action. A job-level `defaults.run.working-directory` applies **only to `run:` steps** — it does **not** reach `uses:` action inputs, which resolve against `GITHUB_WORKSPACE` (repo root). This path must therefore be **explicitly prefixed** to `apps/flutter_app/build/app/outputs/bundle/release/app-release.aab`.

### Fix design (what this intent will implement)

1. **Move** both workflow files from `apps/flutter_app/.github/workflows/` to a new **repo-root `.github/workflows/`** so GitHub Actions discovers them.
2. **Add** `defaults.run.working-directory: apps/flutter_app` at the **job level** in both workflows — covers every `run:` step in one declaration.
3. **Explicitly prefix** the Android `releaseFiles:` action input to `apps/flutter_app/build/app/outputs/bundle/release/app-release.aab` (because `defaults.run` cannot reach a `uses:` action's `with:` inputs).
4. **No other changes** — triggers (`workflow_dispatch`-only), secret names, action versions, Flutter version (`3.35.4`), build flags, and deploy logic all stay exactly as-is.

### Design rationale / trade-offs considered

- **Alternative A — per-step `working-directory` on every `run:` step.** Rejected: more verbose, more error-prone (easy to miss a step), and equivalent in effect to the single job-level default. The job-level `defaults.run.working-directory` is the least-repetition, hardest-to-get-wrong option.
- **Alternative B — `cd apps/flutter_app` at the top of each script block.** Rejected: doesn't persist across separate `run:` steps (each step is a fresh shell), so it would have to be repeated in every block — strictly worse than the default.
- **Chosen approach** minimizes surface area (two additions per file plus one path prefix), keeps every workflow's semantics identical to today, and is trivially reversible. The only subtlety — that `defaults.run` doesn't reach `with:` inputs — is handled explicitly rather than being left as a latent second bug.

### Reversibility

Fully reversible: the change is a file move plus a handful of YAML lines. No infrastructure, secrets, or external configuration change. If the fix regressed, reverting the workflow files restores the prior (broken-but-known) state.
