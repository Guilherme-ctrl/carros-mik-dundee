# Reverse Engineering Timestamp — `mobile/`

| Field | Value |
|---|---|
| Date | 2026-07-20 |
| Pass | First reverse-engineering pass for this project |
| Scope of analysis | Full `mobile/` Flutter codebase (`lib/`, `test/`, `pubspec.yaml`, native scaffolds, `.github/workflows/`) |
| Cross-referenced (read-only) | `supabase/migrations/`, `supabase/functions/` — for backend contract confirmation only; not scanned as its own repo in this intent |
| Commit hash | Not captured — workspace has no commits yet (`git log` empty; all tracked/untracked files predate any commit) |
| Trigger | AI-DLC intent `260720-codebase-mapping` (scope `codebase-mapping`) |

## Freshness Note

Per this stage's `condition` frontmatter ("Always rerun for freshness"),
this codekb should be regenerated whenever `mobile/` changes meaningfully
(new features, dependency upgrades, architectural shifts) — a stale
codekb should not be trusted as current after significant commits land.
