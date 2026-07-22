# Code Generation Plan — `fix-ci-workflow-discovery`

> Unit: `fix-ci-workflow-discovery` (single unit, whole-Bolt scope)
> Traces to: `inception/requirements-analysis/requirements.md`

**No new tests**: this is a CI-configuration-only change (YAML structure),
not application logic — there is no unit to test in the traditional
sense. Verification is YAML syntax validation + manual structural review
per requirements.md Constraint C-1 (Q3), not a test suite.

## Steps

- [x] **Step 1 — Create root `.github/workflows/`** (FR-1.1)
  Create the directory if it doesn't exist.

- [x] **Step 2 — Move both workflow files** (FR-1.2, FR-1.3)
  Move `apps/flutter_app/.github/workflows/deploy-android.yml` and
  `deploy-ios.yml` to `.github/workflows/` at the repo root, exact
  filenames preserved. Remove the now-empty
  `apps/flutter_app/.github/workflows/` (and `.github/` if it's left
  empty).

- [x] **Step 3 — Add `defaults.run.working-directory`** (FR-2.1)
  In both moved files, add `defaults: { run: { working-directory:
  apps/flutter_app } }` at the job level (`build-and-deploy` job in
  both). No other job-level structure changes.

- [x] **Step 4 — Fix the Android `releaseFiles:` path** (FR-2.2)
  In `deploy-android.yml`, change `releaseFiles:
  build/app/outputs/bundle/release/app-release.aab` to
  `releaseFiles: apps/flutter_app/build/app/outputs/bundle/release/app-release.aab`.

- [x] **Step 5 — Verify no other action `with:` inputs need the same
  treatment** (FR-2.3)
  Re-confirm `deploy-ios.yml`'s three `uses:` blocks (flutter-action,
  the cert-import/profile-install steps are `run:` not `uses:` — confirm
  this) have no repo-relative `with:` path inputs; none expected per RE.

- [x] **Step 6 — Verification** (Q3: YAML validation + manual review)
  Parse both moved files as YAML to confirm syntactic validity. Manually
  re-walk every relative path identified in the RE scan
  (`codekb/carros-mik-dundee/architecture.md` § CI/CD Architecture) and
  confirm each now resolves correctly from the new location (either via
  the job-level default, or explicitly, for the one action-input case).

No build/deploy logic changes, no new triggers, no new steps, no
filename changes — this unit is a pure structural relocation + path fix,
per requirements.md FR-3.
