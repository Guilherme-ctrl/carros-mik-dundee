# Code Quality Assessment — Carros Mik Dundee

> Reverse-engineered artifact. Adapted pass, 2026-07-22 (intent `260722-fix-ci-workflow-discover`). Leads with the CI-discovery bug this intent fixes; carries forward still-relevant prior-pass findings without re-deriving them. Two prior CRITICAL findings are now **resolved** by the restructuring (see below).

## 🔴 PRIMARY FINDING — Flutter deploy workflows are undiscoverable by GitHub Actions

**Severity: High (blocking for mobile releases).** After the `mobile/` → `apps/flutter_app/` restructuring, both deploy workflows live at `apps/flutter_app/.github/workflows/` (`deploy-android.yml`, `deploy-ios.yml`). GitHub Actions **only discovers workflows under a repository-root `.github/workflows/`**; a nested one is invisible. Verified: `ls .github` at repo root → does not exist. **Net effect: neither Android nor iOS deploy can be triggered at all** — the `workflow_dispatch` entries do not appear in the Actions UI.

**Impact:** the entire mobile release path (Play Internal Testing + TestFlight) is silently broken. No error is raised anywhere; the workflows simply never register. Any attempt to cut a mobile build via CI fails to find a runnable workflow.

**Secondary defect that a naive "just move the files" would introduce:** both workflows assume CWD is already the Flutter package root (the old layout where repo root == package root). No `defaults.run.working-directory` or per-step `working-directory` is declared, and every `run:` command uses package-relative paths (`flutter pub get`, `android/app/...`, `build/...`). Moving them to the repo root without a working-directory fix would make every relative path resolve against the wrong directory.

**Fix (design in `architecture.md` § CI/CD Architecture):**
1. Move both files to a new repo-root `.github/workflows/`.
2. Add `defaults.run.working-directory: apps/flutter_app` at the job level in both (covers all `run:` steps).
3. Explicitly prefix the Android `releaseFiles:` **action input** to `apps/flutter_app/build/app/outputs/bundle/release/app-release.aab` — a job-level `defaults.run` does **not** reach a `uses:` action's `with:` inputs, which resolve against `GITHUB_WORKSPACE`. This is the one path the default cannot cover; leaving it unprefixed would be a latent second bug.
4. No other changes (triggers, secret names, action/Flutter versions, build flags all unchanged).

Fully reversible (file move + a few YAML lines).

## ✅ Resolved since the prior pass (were CRITICAL)

- **Apple `.p8` signing key exposure (was 🔴 CRITICAL, mobile).** The prior pass flagged a real App Store Connect `.p8` sitting untracked-but-**unignored** at the workspace root. It is now handled correctly: `deploy-ios.yml` reconstructs the key at runtime from the `APPSTORE_API_PRIVATE_KEY` secret into `~/.appstoreconnect/private_keys/`, and the workflow itself documents that the file is not committed and is covered by `*.p8` in `.gitignore`. The keystore (`android/app/mik-dundee-release.jks`) and `google-services.json` are likewise present in the working tree but correctly `.gitignore`d. **No secret is committed.** (Independently confirmed by the developer scan; not re-verified here beyond that.)
- **Duplicate stale `web/` copy at workspace root (was 🔴 CRITICAL, web).** The restructuring removed the root-level duplicate app tree; `apps/web_app/` is now the single canonical web package. Resolved.

## 🟠 Carry-forward — service_role key in web client env (latent, not re-verified this pass)

The prior pass flagged `VITE_SUPABASE_SERVICE_ROLE_KEY` present in the web app's `.env.local` (gitignored, not committed, and — at prior scan — referenced nowhere in the client bundle). A `service_role` key bypasses RLS and must never be shippable to a browser; the `VITE_` prefix marks it as browser-exposable, which is the opposite of what a service_role key needs. Remediation unchanged: remove the variable from `.env(.local/.example)` entirely (privileged ops already route through server-side Edge Functions); rotate if ever used. **Not re-scanned in this CI-scoped pass** — flagged as still-open pending confirmation against `apps/web_app/`.

## Carry-forward process gaps (both apps, unchanged)

- **Test coverage ~0%.** Flutter `test/widget_test.dart` is the unmodified counter template referencing a non-existent `MyApp()` — it does not compile; no `bloc_test`/`mockito`/coverage tooling. Web has no test framework installed at all. This violates the team's 80% floor for `feature`/`mvp` scope going forward (existing code is not retroactively required to hit it, but new work must add tests).
- **No CI quality gate.** Both Flutter workflows are `workflow_dispatch`-only deploy pipelines with no `flutter analyze`/`flutter test` step; web has no GitHub Actions at all (Vercel git-integration only). Nothing enforces lint, type-check, test, or a green build before a change ships. (Note: this bugfix restores *discoverability* of the deploy workflows — it does not add a quality gate; a CI gate remains a separate, recommended future Bolt.)
- **Linting present but not gated.** Flutter `flutter_lints` (stock) and web ESLint (`typescript-eslint recommended`, non-type-checked) both run only locally.

## Carry-forward code-level debt (lower severity, unchanged)

- Flutter: `debug_auth_uid()` debug RPC in the production location path; ~12 suppressed `print()` calls logging PII (email, lat/lng); duplicated `cars` lookup; unused `google_maps_flutter`/`flutter_secure_storage`; coarse all-`requests` realtime subscription (by-design, documented).
- Web: unused `@tanstack/react-query`; two `RequestDetailSidebar.tsx` + per-feature status-badge duplication; ESLint not type-aware, no explicit `"strict": true`; Sentry `tracesSampleRate: 1.0`.
- Web type hygiene remains genuinely clean (0 `any`/`@ts-ignore`/`eslint-disable`/`TODO` at prior scan).

## Summary verdict

The restructuring closed both prior CRITICAL findings (the exposed `.p8` and the duplicate web copy). The **one open blocking issue is the undiscoverable Flutter deploy workflows** — a mechanical but release-breaking defect with a small, reversible, well-scoped fix. The standing process gaps (0% tests, no CI quality gate) and the latent web `service_role` footgun persist and remain the right targets for follow-up work, but are outside this bugfix's scope.
