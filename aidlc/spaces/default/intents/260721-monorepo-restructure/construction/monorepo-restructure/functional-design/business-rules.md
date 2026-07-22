# Business Rules — `monorepo-restructure`

> No application-domain business rules are added or changed by this Bolt.
> The rules below are this unit's own invariants — the constraints code
> generation MUST satisfy for the migration to count as correct — derived
> directly from `requirements.md`'s FRs/NFRs/constraints and this
> project's `Forbidden`/`Mandated` rules (`aidlc/spaces/default/memory/
> project.md`).

## Structural Invariants

| # | Rule | Source | Verification |
|---|------|--------|---------------|
| R1 | No file under `apps/flutter_app/` may import/reference anything under `apps/web_app/`, or vice versa | User brief ("no direct imports between Flutter and Web"); NFR-2 | Grep for cross-app relative imports post-move — must return zero |
| R2 | `packages/contracts/` contains documentation only — no `.dart`, `.ts`, `.tsx`, or executable code | FR-3.2 | Directory listing — all files are `.md` |
| R3 | The move MUST NOT alter any source file's logic — only paths/imports strictly required by the relocation itself | NFR-1 | `apps/flutter_app/` and `apps/web_app/` build/analyze clean post-move (see business-logic-model.md Step 10) |
| R4 | Every file present in `mobile/` or `web/` pre-move MUST be present at the new location post-move (no silent drops) | FR-1.1, FR-1.2 | File count + path diff, pre vs. post |
| R5 | The stale root duplicate web app is deleted in full, not partially archived — including `vercel.json` and `.env.example` (byte-identical to `web/`'s copies, confirmed via `diff`; found at architecture review, not in RE's original file list) | FR-1.4, Q2 | No `src/`, `package.json`, `vite.config.ts`, `vercel.json`, `.env.example`, etc. remain at workspace root after the Bolt |

## Security Invariants

| # | Rule | Source | Verification |
|---|------|--------|---------------|
| R6 | `*.p8` MUST be covered by a `.gitignore` rule before any `git add` touches the repository | FR-2.1; project.md `Forbidden`: "NEVER commit a signing key... without a .gitignore rule covering it first" | `git check-ignore -v '*.p8'` exits 0 |
| R7 | `AuthKey_K44R29RA89.p8`'s **contents** MUST NOT appear in any AI-DLC artifact (this design, memory.md, audit log, requirements.md) — filename references only | NFR-4 | Manual review — already satisfied by every artifact written so far in this intent |
| R8 | No new `service_role`-style privileged key is introduced into either app's client-side env during the move | project.md `Forbidden`: never reference a privileged/RLS-bypassing key from client code | The pre-existing `web/.env.local` risk is carried forward unchanged (Out of Scope in requirements.md), not newly introduced |
| R9 | A second Apple signing key, `mobile/AuthKey_5845VRXS8H.p8` (found at architecture review — not in the original RE scan or requirements.md), moves with `mobile/` → `apps/flutter_app/` and stays covered by the existing `AuthKey_*.p8` rule in `mobile/.gitignore`; no separate remediation step is needed since it was never unprotected, but this Bolt's completion summary MUST acknowledge it exists so it isn't mistaken for a newly-discovered gap later | Architecture review finding | `git check-ignore -v apps/flutter_app/AuthKey_5845VRXS8H.p8` exits 0 post-move |

## Documentation Invariants

| # | Rule | Source | Verification |
|---|------|--------|---------------|
| R10 | Root `README.md` covers all sections listed in requirements FR-4.1 | FR-4.1 | Section-by-section checklist at code-generation review |
| R11 | Each of the 2 ADRs has `## Context`, `## Decision`, `## Consequences`, `## Alternatives Rejected` | FR-4.3; Inception Phase Guardrails ("All ADRs must include: Context, Decision, Consequences, and Alternatives Rejected") | Heading presence check |
| R12 | `packages/contracts/README` (or top-level doc) states explicitly that the directory is documentation-only and will never hold shared Dart/TypeScript runtime code | User brief: "Não tente compartilhar código Dart com TypeScript" | Manual review of the file's own text |
| R13 | Every `ContractEntry` names at least one primary file per consuming app (not just the app name) — closes the FR-3.1 acceptance gap found at architecture review (Q1's "table only" answer under-specified granularity vs. what FR-3.1 actually requires) | FR-3.1 acceptance criterion; architecture review finding | Spot-check 3 random `ContractEntry` rows in `packages/contracts/` — each names a real file path per consumer |

## Explicit Non-Rules (things this Bolt deliberately does NOT enforce)

- No test-coverage threshold applies to this Bolt (Q6 / FR-5.3) — `org.md`'s
  80% floor is a `feature`/`mvp` rule, not retroactive, and the user
  explicitly chose not to touch tests here.
- No CI-gate rule applies to this Bolt (Q5 / FR-5.2) — `ci-pipeline` is
  out of this intent's scope grid.
- No root-command-runner convention is established (Q4 / FR-5.1).
