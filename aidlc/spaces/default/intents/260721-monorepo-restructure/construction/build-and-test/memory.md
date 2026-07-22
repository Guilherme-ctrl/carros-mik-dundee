<!-- INVARIANT: examples are single-line HTML comments so a fresh template parses to total=0 (MEMORY_EMPTY). Do NOT un-comment or split across lines. t100 guards this. -->
> This file is maintained by the orchestrator during stage execution. Add observations at the gate ritual, not by editing here directly.

## Interpretations
<!-- example: 2026-05-29T10:14:32Z — chose REST over GraphQL; the consuming team only needs CRUD, revisit if subscriptions land -->

## Deviations
<!-- example: 2026-05-29T10:14:32Z — skipped the optional caching layer the stage prose suggested; the dataset is small enough that it adds risk -->
- 2026-07-22T01:20:00Z — Skipped integration-test-instructions.md, performance-test-instructions.md, security-test-instructions.md. Stage frontmatter's `produces` lists all 7 possible files, but Step 4-8's prose is explicit: "Minimal strategy — generate ONLY unit-test-instructions.md ... Skip all other test types." This unit also has no new integration surface, no NFR performance targets, and its security-relevant work was already verification-checked (not test-suite-based) at code-generation. Consistent with functional-design's precedent of skipping conditional/inapplicable optional artifacts rather than padding them with hollow content.
- 2026-07-22T01:20:00Z — unit-test-instructions.md documents existing test tooling rather than new tests, per the same FR-5.3/Q6 override already applied and approved at code-generation. Not a new decision, just consistent application of one.

## Tradeoffs
<!-- example: 2026-05-29T10:14:32Z — picked TDD over BDD this run; the team is unit-first and the domain is well-understood -->

## Open questions
<!-- example: 2026-05-29T10:14:32Z — confirm the retention window with compliance before the next stage hardens the schema -->
- 2026-07-22T01:25:00Z — `npm run lint` in apps/web_app/ was actually executed for the first time in this project's history (RE only assessed config, never ran it) and returned 5 errors/3 warnings, all React-hooks-purity rule violations in pre-existing files this Bolt didn't touch. Confirmed pre-existing, not a regression, but genuinely new information the codekb didn't have. Flagged in build-and-test-summary.md as a carry-forward; not fixed here (out of scope per Q5/Q6).
