<!-- INVARIANT: examples are single-line HTML comments so a fresh template parses to total=0 (MEMORY_EMPTY). Do NOT un-comment or split across lines. t100 guards this. -->
> This file is maintained by the orchestrator during stage execution. Add observations at the gate ritual, not by editing here directly.

## Interpretations
<!-- example: 2026-05-29T10:14:32Z — chose REST over GraphQL; the consuming team only needs CRUD, revisit if subscriptions land -->

## Deviations
<!-- example: 2026-05-29T10:14:32Z — skipped the optional caching layer the stage prose suggested; the dataset is small enough that it adds risk -->
- 2026-07-22T02:20:00Z — bugfix scope skips units-generation/functional-design/nfr-design/infrastructure-design (all optional/required:false consumes for this stage), so worked directly from requirements.md. Resolved `{unit-name}` to `fix-ci-workflow-discovery` (single-iteration fallback, same pattern as the prior refactor intent). No worktree created — same zero-commit/no-`main`-ref condition documented as a project rule from the prior intent's code-generation stage applies here too.

## Tradeoffs
<!-- example: 2026-05-29T10:14:32Z — picked TDD over BDD this run; the team is unit-first and the domain is well-understood -->

## Open questions
<!-- example: 2026-05-29T10:14:32Z — confirm the retention window with compliance before the next stage hardens the schema -->
