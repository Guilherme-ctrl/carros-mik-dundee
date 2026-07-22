# Evidence — Practices Discovery

> Discovered 2026-07-21. Per-agent scan findings from Step 2 (brownfield
> multi-agent evidence dispatch), plus the interview record from Step 3.
> Freshness trail for re-runs.

## Sources Scanned

- `mobile/` — `.git` (nested repo), `.github/workflows/{deploy-android,deploy-ios}.yml`, `analysis_options.yaml`, `pubspec.yaml`, `test/widget_test.dart`, `.gitignore`
- `web/` (workspace root) — `vercel.json`, `web/vercel.json`, `web/.vercel/project.json`, `eslint.config.js`, `package.json`, `.env.example`
- `supabase/` — `config.toml`, `.temp/project-ref`, `.temp/linked-project.json`, `migrations/*.sql` (RLS policies), `functions/` (9 edge functions)
- Reverse-engineering codekb — `aidlc/spaces/default/codekb/{mobile,web}/*.md` (all 18 artifacts, read as head-start context by each scanning agent)

## Agent Findings

### aidlc-pipeline-deploy-agent (branching, CI triggers, deployment cadence, environment topology)

- **Branching**: insufficient evidence — no commits, no branches exist yet in either the root repo or the nested `mobile/` repo. Framework default (trunk-based, squash, base/target `main`) applies pending affirmation; confirmed at the interview.
- **CI triggers**: `mobile/` has two `workflow_dispatch`-only (manual) release-publish workflows; no push/PR-triggered verification workflow exists anywhere. `web/` and `supabase/` have zero CI config.
- **Deployment cadence**: manual/gated for `mobile/` (store-review-appropriate); Vercel git-integration implied but unconfirmed for `web/` (no push has happened yet); fully manual CLI for `supabase/` (least mature link).
- **Environment topology**: single-environment (production-only) across all three packages — no staging tier in any config file.

### aidlc-quality-agent (testing posture)

- Confirmed `mobile/test/widget_test.dart` is the unmodified `flutter create` counter template — does not compile against the real app. No test tooling beyond the SDK default.
- Confirmed `web/` has zero test files, zero test framework installed, no test script.
- Confirmed CI (where it exists, in `mobile/`) never invokes tests — deploy pipelines ship regardless of test state.
- Verdict: testing posture is test-absent, not TDD/BDD/test-after. 0% actual coverage vs. org's 80% floor for `feature`/`mvp`.

### aidlc-developer-agent (code style, architectural boundaries)

- Naming/layering confirmed language-idiomatic and package-scoped — not a cross-package conflict.
- `mobile/` enforces Clean Architecture with two confirmed boundary leaks (`start_location_tracking.dart` use-case and `comments_section.dart` widget reach Supabase directly, bypassing the datasource layer).
- `web/` is hook-centric with no domain layer — a deliberate, different convention for a different package/language, not a defect.
- Error handling is package-scoped and internally consistent within each package: `Either<Failure,T>` (mobile) vs. `try/catch` + `react-hot-toast` with PT-BR messages (web).

### aidlc-devsecops-agent (security posture, lint, supply chain)

- Confirmed **`mobile/` is its own nested git repo** (`mobile/.git`), separate from the root repo — this explains the inconsistent `.gitignore` coverage: `mobile/.gitignore` covers `AuthKey_*.p8` and keystores; the **root `.gitignore` does not**, which is the direct cause of the previously-surfaced critical finding (unignored `AuthKey_K44R29RA89.p8` at the workspace root).
- No SAST/DAST, no secret scanning, no dependency-update automation (no Dependabot/Renovate) anywhere across `mobile/`, `web/`, or `supabase/`.
- Linting is configured (`flutter_lints`, ESLint 9 non-type-checked) but not enforced in CI in either package; `supabase/`'s 9 Deno edge functions have no linting at all.
- Supabase RLS is a genuine strength: all 10 tables have RLS enabled with role-scoped policies. Caveat: no `FORCE ROW LEVEL SECURITY`, so `service_role`-executed edge functions bypass RLS by design (expected, not a defect, but worth knowing).
- Recommended highest-leverage additions (not yet actioned): secret scanning (gitleaks), a root `.gitignore` rule for `*.p8`/`AuthKey_*`, wiring the existing lint scripts into CI, and Dependabot/Renovate.

## Interview Record (Step 3)

| Area | Question | Answer |
|---|---|---|
| Way of Working | Confirm trunk-based + squash as the intended flow? | Yes — confirmed |
| Walking Skeleton | Always run for greenfield scope, or scope-dependent? | Always, for `mvp`/`feature`/`enterprise` |
| Testing Posture | Adopt org's 80% floor going forward despite 0% legacy baseline? | Yes — adopt the 80% floor |
| Deployment | Confirm the mixed manual/continuous/manual model across packages? | Yes — confirmed as intended |

Logged via `aidlc-log.ts decision`/`answer` under stage `practices-discovery`.
