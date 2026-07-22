# Functional Design — Clarifying Questions

> Unit: `monorepo-restructure` (single unit — refactor scope skips
> units-generation; this Bolt covers the whole restructuring as one unit).
> Requirements are already detailed and unambiguous (see
> `inception/requirements-analysis/requirements.md`); the questions below
> cover implementation-level details not yet decided.

## Question 1: `packages/contracts/` documentation depth

FR-3.1 requires a reference doc of the shared Supabase surface. How much
detail should it carry?

A: Table only — one row per table/RPC/Edge Function: name, one-line purpose, which app(s) call it. Fast to produce, fast to scan.
B: Table plus per-RPC parameter signatures and per-table key columns (drawn from the codekb's existing `api-documentation.md` files) — more useful as a real reference, more content to keep in sync later.
X. Other (please specify)

[Answer]: A — Só tabela resumida.

## Question 2: ADR granularity

FR-4.3 requires at least one ADR under `docs/adr/`. How many, and covering what?

A: One ADR — "Monorepo with independent apps under apps/" — covering the whole shape (apps/ nesting, packages/ convention, and the decision not to share code) in one document.
B: Two ADRs — one for "apps/ layout" (the physical move) and one for "packages/ is docs-only, no shared runtime code between Dart and TypeScript" — separable decisions with separable rationale.
X. Other (please specify)

[Answer]: B — Dois ADRs separados (layout apps/ e packages/ docs-only).

## Question 3: Committing the result

This repo has zero commits — everything is currently untracked. Should
code generation for this Bolt end with the reorganized tree staged/
committed, or left uncommitted for manual review?

A: Leave everything uncommitted (matches this session's `git` safety default — commits happen only when explicitly requested) — you review `git status`/`git diff` yourself and commit when ready.
B: Stage the changes (`git add`) but do not commit — one step closer, still lets you review `git diff --staged` before committing.
X. Other (please specify)

[Answer]: A — Deixar sem commit; revisão manual antes de commitar.
