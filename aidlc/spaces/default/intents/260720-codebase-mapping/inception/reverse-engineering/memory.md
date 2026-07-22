<!-- INVARIANT: examples are single-line HTML comments so a fresh template parses to total=0 (MEMORY_EMPTY). Do NOT un-comment or split across lines. t100 guards this. -->
> This file is maintained by the orchestrator during stage execution. Add observations at the gate ritual, not by editing here directly.

## Interpretations
<!-- example: 2026-05-29T10:14:32Z — chose REST over GraphQL; the consuming team only needs CRUD, revisit if subscriptions land -->
- 2026-07-20T17:15:00Z — Intent's registered repo set is `mobile` and `web` only; `supabase/` (migrations, edge functions) was treated as shared backend context and cross-referenced read-only from both scans/syntheses rather than reverse-engineered as its own repo with its own 9-artifact codekb.

## Deviations
<!-- example: 2026-05-29T10:14:32Z — skipped the optional caching layer the stage prose suggested; the dataset is small enough that it adds risk -->
- 2026-07-20T17:22:00Z — Step 3 (Architect Synthesis) is declared `mode: subagent`. Both architect Task dispatches (mobile, web) were terminated early by an API session-limit error after partially writing artifacts (mobile: 4/9, web: 1/9). Rather than retry the subagent dispatch, the conductor completed the remaining artifacts (mobile: 5, web: 8) directly inline, using the already-captured developer scan results as source material, to avoid a second session-limit failure and to keep the stage moving. Content/format was kept consistent with the subagent-authored files as a style reference.

## Tradeoffs
<!-- example: 2026-05-29T10:14:32Z — picked TDD over BDD this run; the team is unit-first and the domain is well-understood -->

## Open questions
<!-- example: 2026-05-29T10:14:32Z — confirm the retention window with compliance before the next stage hardens the schema -->
- 2026-07-20T17:25:00Z — `web/` scan found a full duplicate, older copy of the React app at the workspace root (outside `web/`): `src/`, `package.json`, `vite.config.ts`, `tsconfig*.json`, `index.html`. Flagged as CRITICAL in `web/code-quality-assessment.md` but not resolved — needs a team decision (delete vs. archive) before the next RE pass.
- 2026-07-20T17:25:00Z — Two real, unmitigated secrets found during scanning, surfaced to the user directly and documented in each repo's code-quality-assessment.md: (1) `AuthKey_K44R29RA89.p8` (real Apple/App Store Connect private key) sits at the workspace root, untracked AND not covered by any .gitignore rule — a `git add -A` would commit it. (2) `web/.env.local` (gitignored, not tracked) holds a real Supabase service_role JWT under a `VITE_`-prefixed name — not currently read by any code, but a footgun if ever referenced. Both need direct user remediation outside this workflow.
