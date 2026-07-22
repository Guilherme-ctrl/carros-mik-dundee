<!-- INVARIANT: examples are single-line HTML comments so a fresh template parses to total=0 (MEMORY_EMPTY). Do NOT un-comment or split across lines. t100 guards this. -->
> This file is maintained by the orchestrator during stage execution. Add observations at the gate ritual, not by editing here directly.

## Interpretations
<!-- example: 2026-05-29T10:14:32Z — chose REST over GraphQL; the consuming team only needs CRUD, revisit if subscriptions land -->

## Deviations
<!-- example: 2026-05-29T10:14:32Z — skipped the optional caching layer the stage prose suggested; the dataset is small enough that it adds risk -->
- 2026-07-22T00:30:00Z — This unit introduces zero new business logic and zero new application domain entities (it's a pure directory/documentation restructuring). Reframed `business-logic-model.md` around the migration process itself and `domain-entities.md` around repo-structure entities (Application, ContractEntry, ADR) rather than leaving them hollow or inventing fictional business content. `frontend-components.md` (optional_produces, UI-kind only) was skipped entirely — no UI component work exists in this unit beyond replacing README text.
- 2026-07-22T00:30:00Z — No units-generation/application-design artifacts exist (refactor scope skips both, per stage file's own documented fallback). Used the codekb (`aidlc/spaces/default/codekb/mobile/`, `.../web/`) as the de-facto application design, as the stage file instructs. Resolved the engine's `{unit-name}` placeholder to `monorepo-restructure` (single-iteration fallback, no per-unit directive from the engine since no unit-of-work artifact exists).

## Tradeoffs
<!-- example: 2026-05-29T10:14:32Z — picked TDD over BDD this run; the team is unit-first and the domain is well-understood -->

## Open questions
<!-- example: 2026-05-29T10:14:32Z — confirm the retention window with compliance before the next stage hardens the schema -->
- 2026-07-22T00:45:00Z — Architecture reviewer (iteration 1/2) returned NOT-READY: (1) FR-3.1's acceptance criterion demands file-level granularity but Q1's "table only" answer + the original ContractEntry design only captured app-level granularity — fixed by adding a `primary_files` column to ContractEntry (business-logic-model.md, business-rules.md R13, domain-entities.md). (2) Root `vercel.json` and `.env.example` are also byte-identical stale-duplicate files (confirmed via `diff`, missed by both the original RE scan and requirements.md FR-1.4) — added to the deletion list and R5. (3) A second untracked signing key `mobile/AuthKey_5845VRXS8H.p8` exists, already covered by `mobile/.gitignore`'s existing `AuthKey_*.p8` rule — not an active exposure, but added as R9 so it's acknowledged rather than silently missed. All three fixed inline without re-asking the user (implementation-level corrections, not new decisions).
