# Reverse Engineering Timestamp — `web/`

| Field | Value |
|---|---|
| Date | 2026-07-20 |
| Pass | First reverse-engineering pass for this project |
| Scope of analysis | Full `web/` React+Vite codebase (`src/`, `package.json`, Vite/TS/ESLint config, `vercel.json`, `.env.example`) |
| Cross-referenced (read-only) | `supabase/migrations/`, `supabase/functions/` — for backend contract confirmation only; not scanned as its own repo in this intent |
| Commit hash | Not captured — workspace has no commits yet (`git log` empty; all tracked/untracked files predate any commit) |
| Trigger | AI-DLC intent `260720-codebase-mapping` (scope `codebase-mapping`) |

## Freshness Note

Per this stage's `condition` frontmatter ("Always rerun for freshness"),
this codekb should be regenerated whenever `web/` changes meaningfully
(new features, dependency upgrades, architectural shifts) — a stale
codekb should not be trusted as current after significant commits land.

## Open Item Flagged During This Pass

The workspace root contains a duplicate, older copy of this app (`src/`,
`package.json`, `vite.config.ts`, etc. at
`/Users/soares/dev/carros-mik-dundee/`, outside `web/`). This RE pass
scoped strictly to `web/` per the intent's registered repo set; the root
duplicate was flagged in `code-quality-assessment.md` (Finding A) but not
scanned as a separate artifact set. Recommend the team resolve which copy
is canonical before the next RE pass.
