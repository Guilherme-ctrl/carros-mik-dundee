# Reverse Engineering Timestamp — Carros Mik Dundee

| Field | Value |
|---|---|
| Date | 2026-07-22 |
| Pass | Scoped/adapted pass — **not** a full re-scan |
| Builds on | Full pass `260720-codebase-mapping` (2026-07-20), whose `mobile/` and `web/` codekb remain substantively accurate |
| Trigger | AI-DLC intent `260722-fix-ci-workflow-discover` (scope `bugfix`, Minimal depth) |
| Scope of analysis | **CI / deployment surface + path corrections only.** The Flutter GitHub Actions workflows (`deploy-android.yml`, `deploy-ios.yml`) were read in full and analyzed in depth for the discovery bug; all other artifacts were adapted from the prior pass with paths updated (`mobile/`→`apps/flutter_app/`, `web/`→`apps/web_app/`) and genuinely-changed facts reflected. Application internals (features, entities, hooks, data flow) were **not** re-scanned. |
| Cross-referenced (read-only) | `packages/contracts/supabase-surface.md` (now the authoritative shared-API reference), current repo tree, the two Flutter workflow files, repo-root `.github/` absence |
| Commit hash | Not captured — workspace state as of 2026-07-22 |

## What changed since the prior pass

- Restructuring by a prior intent: `mobile/` → `apps/flutter_app/`, `web/` → `apps/web_app/`; new `packages/contracts/` (docs) and `docs/adr/` added.
- Two prior CRITICAL findings **resolved**: the unignored Apple `.p8` (now secret-supplied at runtime, `.gitignore`d) and the duplicate stale `web/` copy at the workspace root (removed).
- One **new** defect surfaced by the restructuring: the Flutter deploy workflows are now nested under `apps/flutter_app/.github/workflows/` and are undiscoverable by GitHub Actions — the target of this intent. See `architecture.md` § CI/CD Architecture and `code-quality-assessment.md`.

## Freshness note

This is a deliberately narrow, CI-focused adaptation. For anything beyond the CI/deployment surface and path corrections, treat the prior full pass as the source of depth. A full re-scan of `apps/flutter_app/` and `apps/web_app/` should be run if the application code (not just its location) changes meaningfully. The prior-pass per-app codekb still lives at `aidlc/spaces/default/codekb/mobile/` and `.../web/` for detailed reference.
