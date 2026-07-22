# Build and Test Summary — `monorepo-restructure`

## Overall Build Status

Both applications build successfully from their new `apps/` locations.
No source-logic regression was introduced by the restructuring (NFR-1
satisfied) — see `build-test-results.md` for actual command output.

## Prerequisites

- `apps/flutter_app/`: Flutter SDK (3.35.4 used for verification),
  Android/iOS toolchains for platform-specific builds, `--dart-define`
  values (see `dart-define.example`).
- `apps/web_app/`: Node.js (v26.3.0 used for verification), `.env.local`
  populated from `.env.example` (except `VITE_SUPABASE_SERVICE_ROLE_KEY`
  — never populate that one).

## Test Type Inventory

| Test type | Generated? | Why |
|---|---|---|
| Unit tests | Instructions only, no new tests | FR-5.3 / Q6 — this unit adds no business logic; Minimal strategy's default is overridden by an explicit, twice-approved requirement (see `unit-test-instructions.md`) |
| Integration tests | Not generated | Minimal strategy skips this type by default; no new integration surface exists |
| Performance tests | Not generated | Minimal strategy skips this type by default; no NFR performance targets exist for this unit |
| Security tests | Not generated | Minimal strategy skips this type by default; the security-relevant work (the two `.p8` keys) was verification-checked directly in code-generation (R6/R7/R9), not test-suite-based |

## Coverage Expectations

Unchanged from pre-Bolt baseline: 0% on both apps. This Bolt was
explicitly scoped (Q6, FR-5.3, constraint C-2) not to raise or lower it.
Team practice (`team.md`) expects a future `feature`/`mvp`-scoped Bolt
touching either app's code to raise local coverage rather than add to the
untested surface — this restructuring Bolt touched no application code,
so that guidance doesn't apply here.

## Readiness Assessment

- **Build-ready**: Yes — both apps.
- **Test-ready**: Unchanged (0% both apps) — by design, not a gap this
  Bolt introduced.
- **Deployment-ready**: Conditionally — application code is unaffected
  and builds clean, but see Known Limitations below for two external
  steps required before the next deploy of either app actually works.

## Known Limitations / Outstanding Items

Carried forward from `requirements.md` and code-generation, plus one new
finding from this stage:

1. **Vercel Root Directory** (C-4) — must be changed to `apps/web_app/`
   in the Vercel dashboard, or the next `main` push fails to build. Not
   automatable from this repo.
2. **`VITE_SUPABASE_SERVICE_ROLE_KEY`** in `apps/web_app/.env.example` —
   latent risk, out of scope for this Bolt, flagged in both READMEs.
3. **GitHub Actions workflows are not at the repo root** — this predates
   the restructuring (`mobile/.github/workflows/` was never at the repo
   root either; GitHub only discovers workflows under a top-level
   `.github/`). The move preserved this pre-existing condition unchanged;
   fixing it is a CI concern explicitly deferred per Q5. Documented in
   ADR 0001's Consequences.
4. **NEW — `npm run lint` fails with 5 pre-existing errors** in
   `apps/web_app/` (React hooks purity rules) — never previously run,
   now surfaced for the first time. Not a regression from this Bolt (no
   flagged file's logic was touched); recommended as a near-term
   follow-up given Q5 already flagged CI/lint gating as a separate
   piece of work. See `build-test-results.md` for the full file list.

None of these block this Bolt's own acceptance criteria (all of which are
about the move itself, not about pre-existing debt) — they're carried
forward as visible, documented follow-ups rather than silently dropped.
