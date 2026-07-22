# Project-Level Rules

> Project-specific overrides and corrections. Overrides aidlc-team.md
> and aidlc-org.md. Populated by practices-discovery and the
> self-learning loop.
>
> Use sparingly: most teams don't need a project layer. Reach for it
> only when this specific project deviates from team-wide practice in a
> stable, durable way (e.g., "this monorepo project rebases even though
> our team default is squash"; "this legacy project skips the test
> floor because the existing suite is unsalvageable and we accept
> that").

## Way of Working

<!-- Project-specific override. Example: -->
<!-- This monorepo project rebases instead of squash-merging because -->
<!-- the per-package commit history is the audit trail we depend on -->
<!-- for partial-rollback decisions. Override applies to this project -->
<!-- only. -->

## Walking Skeleton

<!-- Project-specific override. Example: -->
<!-- This project skips the walking skeleton because we're rewriting -->
<!-- an existing service in-place — there's no greenfield bootstrap -->
<!-- to gate. -->

## Testing Posture

<!-- Project-specific override. -->

## Deployment

<!-- Project-specific override. -->

## Code Style

<!-- Project-specific override. -->

## Tech Stack

<!-- Technology choices locked for this project. -->

## Decided

<!-- Decisions made in earlier stages that should not be re-asked. -->
<!-- Format: DECIDED: [decision] (Stage [slug], [date]) -->

## Scope Overrides

<!-- Custom scope rules for this project. -->

- Reverse-engineering treats `supabase/` as shared backend context (migrations, edge functions), cross-referenced read-only from `mobile/` and `web/` scans — it is not reverse-engineered as its own repo with its own codekb unless explicitly requested otherwise. (learned 2026-07-21) <!-- cid:reverse-engineering:c1 -->
- While this repository has zero commits (no `main` ref exists yet), Construction stages that would normally isolate work in a Bolt worktree (`aidlc-worktree.ts create --base main`) instead run directly against the main workspace tree — `create --base main` hard-errors on a nonexistent base branch. This override self-obsoletes once the first commit lands and `main` exists as a real ref; re-evaluate worktree usage for Construction at that point. (learned 2026-07-22) (learned 2026-07-22) <!-- cid:code-generation:c1 -->
## Forbidden

<!-- Populated by practices-discovery affirmation gate. -->
<!-- Format: NEVER [behavior] (affirmed [date]) -->
<!-- Example: NEVER throw exceptions across service layer boundaries (affirmed 2026-05-17) -->

- NEVER commit a signing key, API key, or other credential file (e.g. `AuthKey_*.p8`) into the repository without a `.gitignore` rule covering it first — confirm the rule exists before adding any such file. (affirmed 2026-07-21)
- NEVER reference a Supabase `service_role` key (or any privileged/RLS-bypassing key) from client-side code in `web/` or `mobile/`, regardless of environment-variable naming convention (a `VITE_` prefix does not make a key safe to expose). (affirmed 2026-07-21)
## Mandated

<!-- Populated by practices-discovery affirmation gate. -->
<!-- Format: ALWAYS [behavior] (affirmed [date]) -->
<!-- Example: ALWAYS use Result<T,E> for fallible operations in service layer (affirmed 2026-05-17) -->

- ALWAYS run a solo, gated walking-skeleton Bolt first for greenfield scope work (`mvp`, `feature`, `enterprise`) in this project, before any remaining Bolts proceed. (affirmed 2026-07-21)
- ALWAYS enforce an 80% line-coverage floor for `feature`/`mvp` scope work going forward, with tests running in CI before merge — even though the existing `mobile/` and `web/` code currently has ~0% coverage. (affirmed 2026-07-21)
- ALWAYS keep `mobile/`'s and `web/`'s error-handling and architectural conventions package-scoped: `Either<Failure, T>` + Clean Architecture in `mobile/`, hook-centric `try/catch` + toast in `web/`. Do not force one package's convention onto the other. (affirmed 2026-07-21)
## Corrections

<!-- Project-specific corrections from human feedback. -->
<!-- Format: NEVER/ALWAYS [behavior] (learned [date]) -->
