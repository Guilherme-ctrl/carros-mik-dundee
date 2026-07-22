# Discovered Rules — Carros Mik Dundee

> Discovered 2026-07-21. Corrective, agent-facing rules derived from the
> brownfield evidence scan and the affirmation interview. Promotes into
> `.claude/rules/aidlc-project.md` (`## Mandated` / `## Forbidden`) on
> affirmation.

## Mandated

- ALWAYS run a solo, gated walking-skeleton Bolt first for greenfield scope work (`mvp`, `feature`, `enterprise`) in this project, before any remaining Bolts proceed.
- ALWAYS enforce an 80% line-coverage floor for `feature`/`mvp` scope work going forward, with tests running in CI before merge — even though the existing `mobile/` and `web/` code currently has ~0% coverage.
- ALWAYS keep `mobile/`'s and `web/`'s error-handling and architectural conventions package-scoped: `Either<Failure, T>` + Clean Architecture in `mobile/`, hook-centric `try/catch` + toast in `web/`. Do not force one package's convention onto the other.

## Forbidden

- NEVER commit a signing key, API key, or other credential file (e.g. `AuthKey_*.p8`) into the repository without a `.gitignore` rule covering it first — confirm the rule exists before adding any such file.
- NEVER reference a Supabase `service_role` key (or any privileged/RLS-bypassing key) from client-side code in `web/` or `mobile/`, regardless of environment-variable naming convention (a `VITE_` prefix does not make a key safe to expose).
