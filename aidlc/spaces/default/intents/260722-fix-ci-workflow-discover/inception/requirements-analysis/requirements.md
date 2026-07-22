# Requirements — Fix CI Workflow Discovery (`260722-fix-ci-workflow-discover`)

> Scope: `bugfix` · Depth: Minimal · Project type: Brownfield
> Sources: `aidlc/spaces/default/codekb/carros-mik-dundee/{architecture,code-quality-assessment}.md`
> (adapted RE pass), answered questions in `requirements-analysis-questions.md`.

## Intent Analysis

GitHub Actions only auto-discovers workflows under a repository-**root**
`.github/workflows/` directory. After the prior monorepo restructuring
moved `mobile/` → `apps/flutter_app/`, its two deploy workflows
(`deploy-android.yml`, `deploy-ios.yml`) now live at
`apps/flutter_app/.github/workflows/` — a location GitHub Actions never
scans. This was actually a pre-existing condition (the workflows were
equally undiscoverable at `mobile/.github/workflows/` before the move
too), but it's now explicitly targeted for a fix rather than carried
forward silently. The user wants it fixed: relocate both workflows to a
new repo-root `.github/workflows/` and adjust their internal path
assumptions so they still work correctly from the new location, without
changing what they build or deploy.

## Functional Requirements

### FR-1 — Relocate the workflow files

- **FR-1.1**: Create `.github/workflows/` at the repository root.
- **FR-1.2**: Move `apps/flutter_app/.github/workflows/deploy-android.yml`
  and `deploy-ios.yml` to the new root location, keeping their exact
  filenames (Q2: A).
- **FR-1.3**: `apps/flutter_app/.github/` MUST be empty/removed of these
  files after the move (no duplicate copy left behind).

### FR-2 — Fix path assumptions for the new location

- **FR-2.1**: Add `defaults.run.working-directory: apps/flutter_app` at
  the job level in both workflows — covers every `run:` shell step in
  both files (confirmed by RE: `flutter pub get`, keystore/profile
  decode paths, build output paths, Sentry upload paths, the `altool`
  invocation).
- **FR-2.2**: In `deploy-android.yml`, explicitly prefix the
  `r0adkll/upload-google-play@v1` action's `releaseFiles:` input to
  `apps/flutter_app/build/app/outputs/bundle/release/app-release.aab` —
  `defaults.run.working-directory` does NOT reach a `uses:` action's
  `with:` inputs (RE finding, verified against the actual YAML), so this
  needs its own explicit fix or the action fails to find the AAB.
- **FR-2.3**: No other `with:`-input relative paths exist in either
  workflow that need equivalent treatment (RE confirmed iOS has none;
  its cert/profile/key paths are `$RUNNER_TEMP`/`$HOME`-relative, already
  unaffected by the CWD change).

### FR-3 — No behavior change beyond the fix itself (Q1: A)

- **FR-3.1**: Both workflows MUST remain `workflow_dispatch`-only —
  no new trigger (push, pull_request, schedule) is added.
- **FR-3.2**: No new steps are added to either workflow (no analyze/test
  gate, no additional jobs). Adding a quality gate is explicitly deferred
  to a separate, future-scoped Bolt per Q1's answer.
- **FR-3.3**: No secret names, action versions, build flags
  (`--obfuscate`, `--split-debug-info=...`, `--dart-define=...`), package
  name, or track/target values change.

## Non-Functional Requirements

- **NFR-1 (Correctness)**: After the fix, both workflows MUST appear in
  GitHub's Actions tab as manually-runnable workflows (verifiable once
  pushed to GitHub — not verifiable from this local environment, see
  Constraints).
- **NFR-2 (No regression)**: `apps/web_app/`'s Vercel-based deploy is
  completely unaffected — no file under `apps/web_app/` changes as part
  of this fix.
- **NFR-3 (Security)**: No credential values are read, printed, or
  written anywhere as part of this fix — only YAML structure changes.

## Constraints

- **C-1**: Neither `act` nor `actionlint` is installed locally (confirmed
  at Requirements Analysis) — verification is YAML syntax validation +
  manual structural review against the RE-identified path list (Q3: A),
  not a live GitHub Actions execution. True end-to-end confirmation
  (workflows appearing in the Actions tab, a manual dispatch actually
  succeeding) can only happen after this change is pushed to GitHub —
  outside this workflow's reach.
- **C-2**: This repo has zero commits — the same uncommitted-working-tree
  convention from the prior restructuring intent applies here too unless
  the user says otherwise at code generation.

## Assumptions

- **A-1**: GitHub Actions' root-only `.github/workflows/` discovery rule
  is treated as a hard platform constraint, not a configuration option —
  there is no way to make GitHub scan a nested `.github/` directory.

## Out of Scope

- Adding any CI trigger beyond `workflow_dispatch` (push, PR, schedule).
- Adding a lint/analyze/test quality gate to either workflow (Q1).
- Renaming the workflow files (Q2).
- Any change to `apps/web_app/`'s deploy configuration.
- Fixing the pre-existing debt items already carried forward from the
  prior intent (Vercel root directory, `service_role` key, web lint
  errors, 0% test coverage) — unrelated to this specific bug.

## Open Questions

- None blocking — all three clarifying questions were answered without
  ambiguity or contradiction.
