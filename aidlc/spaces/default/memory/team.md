# Team-Level Rules

> This team's affirmed practices and corrections. Overrides aidlc-org.md.
> Populated by practices-discovery affirmation gate. Edit at the gate,
> not directly.

## Way of Working

The team confirms trunk-based development: short-lived feature branches
merged to `main` via squash-merge, no long-lived release branches. No
commit history exists yet to observe directly, but this is the explicitly
affirmed intent going forward — matches the org default.

## Walking Skeleton

For greenfield scope work in this project (`mvp`, `feature`, `enterprise`),
the team always runs a solo, gated walking-skeleton Bolt first before the
remaining Bolts proceed. This is an explicit affirmation, not left to the
framework's scope-dependent fallback.

## Testing Posture

Both `mobile/` and `web/` currently ship with effectively 0% test
coverage — `mobile/`'s only test file is the unmodified Flutter counter
template and does not compile against the real app; `web/` has no test
framework installed at all. Neither package's CI (where CI exists) runs
tests. Despite this legacy baseline, the team adopts the org's 80%
line-coverage floor for `feature`/`mvp` scope work **going forward**: new
work must ship with tests, and tests must run in CI before merge. The
existing 0%-coverage code is not retroactively required to hit 80%
immediately, but any Bolt touching it should raise its local coverage
rather than add to the untested surface.

## Deployment

Deployment cadence is intentionally different per package, and the team
confirms this is the intended model, not a gap to close:

- **`mobile/`** deploys via manually-triggered (`workflow_dispatch`)
  GitHub Actions to Google Play Internal Testing and TestFlight — a
  deliberate human-gated release cadence appropriate for app-store
  review cycles.
- **`web/`** deploys continuously via Vercel's git-integration on push to
  `main` (inferred from `.vercel/project.json`; unconfirmed by an actual
  push since no commits exist yet, but confirmed as the intended model).
- **`supabase/`** (migrations, edge functions) has no pipeline today —
  changes are pushed manually via the Supabase CLI from a developer
  machine. The team accepts this for now; it is the least mature link
  and a candidate for a future infrastructure/CI Bolt.

No staging environment exists at the infrastructure-config level for any
package — all three point at a single (production) environment.

## Code Style

Naming and layering conventions are **language-idiomatic and
package-scoped**, and the team affirms keeping them that way rather than
forcing a single cross-package convention:

- **`mobile/`** (Dart/Flutter): strict Clean Architecture per feature
  (`data → domain → presentation`), `flutter_bloc` Cubits, `Either<Failure, T>`
  (`dartz`) error handling at every use-case/repository boundary, `snake_case`
  files with `PascalCase` classes. Two known boundary leaks exist (Supabase
  reached directly from a use-case and a presentation widget) — tracked as
  debt to fix, not evidence the convention doesn't hold.
- **`web/`** (React/TypeScript): flatter, hook-centric feature slices —
  each feature's `use<Resource>.ts` hooks own Supabase access directly, no
  separate domain/repository layer. `try/catch` at the hook boundary,
  surfaced via `react-hot-toast` with PT-BR user-facing messages.
  `PascalCase` component files, `camelCase` hook/util files.
- The shipped linters (`flutter_lints` stock ruleset for Dart;
  `typescript-eslint recommended` non-type-checked for TS) are treated as
  authoritative for micro-style; no project-wide override is needed on
  top of them.
## Forbidden

<!-- Team-specific forbidden patterns -->

## Mandated

<!-- Team-specific mandates -->

## Corrections

<!-- Self-learning loop appends here. -->
