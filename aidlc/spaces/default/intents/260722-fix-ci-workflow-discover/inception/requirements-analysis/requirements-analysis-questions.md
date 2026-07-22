# Requirements Analysis — Clarifying Questions

> Intent: `260722-fix-ci-workflow-discover` (scope: bugfix, depth: Minimal)
> Source: adapted codekb at `aidlc/spaces/default/codekb/carros-mik-dundee/`
> (see `architecture.md`'s CI/CD Architecture section for the full fix
> design already worked out during reverse engineering).

## Question 1: Scope boundary — discoverability only, or also add gating?

The fix restores GitHub Actions' ability to discover and manually run
`deploy-android.yml`/`deploy-ios.yml` (currently invisible because they
live under `apps/flutter_app/.github/workflows/` instead of the repo
root). Both stay `workflow_dispatch`-only — no automatic trigger is being
added. RE's synthesis flagged adding a quality gate (flutter
analyze/test before deploy) as "a separate recommended future Bolt," not
part of this fix.

A: Discoverability only — move the files, add `defaults.run.working-directory: apps/flutter_app`, fix the Android `releaseFiles:` path prefix. No new triggers, no new gate steps, no analyze/test added to either workflow.
B: Also add a lightweight gate — insert a `flutter analyze` step before the build step in both workflows (fails the deploy if analyze fails), while still keeping `workflow_dispatch`-only triggers.
X. Other (please specify)

[Answer]: A — Discoverability only.

## Question 2: Filenames and location at the new root

A: Keep the exact filenames (`deploy-android.yml`, `deploy-ios.yml`) at the new `.github/workflows/` root location — minimal diff, matches what RE's fix design already assumes.
B: Rename with a `flutter-` or `mobile-` prefix (e.g. `flutter-deploy-android.yml`) since `.github/workflows/` is now a shared, repo-root location where `apps/web_app/` could plausibly get its own workflows later too — avoids ambiguity about which app a workflow file targets just from its name.
X. Other (please specify)

[Answer]: A — Keep the exact filenames.

## Question 3: Verification approach

Neither `act` nor `actionlint` is installed locally, and actually running
`workflow_dispatch` requires a live GitHub Actions runner with real
secrets — this can't be exercised end-to-end from this environment.

A: Verify via YAML syntax validation (parse both files as YAML) plus a careful manual structural diff review (confirm every relative path identified in the RE scan is now correctly prefixed/covered) — no live GitHub Actions run.
B: Same as A, plus install `actionlint` locally (via Homebrew) for static workflow-schema validation as an extra check.
X. Other (please specify)

[Answer]: A — YAML syntax validation + manual structural review, no new tools installed.
