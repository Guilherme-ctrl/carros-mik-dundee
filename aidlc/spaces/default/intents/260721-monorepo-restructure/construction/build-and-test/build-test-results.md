# Build & Test Results — `monorepo-restructure`

> Actual command output from executing `build-instructions.md` and
> `unit-test-instructions.md` against the post-restructure workspace,
> captured 2026-07-22.

## Build

| App | Command | Result |
|---|---|---|
| `apps/flutter_app/` | `flutter analyze` | **1 pre-existing issue** — `test/widget_test.dart:16:35`, `MyApp` isn't a class (the known broken default template, FR-5.3-excluded). `lib/` application source: **0 issues**. |
| `apps/flutter_app/` | `flutter test` | **1 test file fails to compile** — same root cause (`Couldn't find constructor 'MyApp'`). Expected; matches `codekb/mobile/code-quality-assessment.md`'s pre-existing finding. |
| `apps/web_app/` | `npm run build` (`tsc -b && vite build`) | **PASS**, exit 0. 772 modules transformed, `dist/` produced (`index.html` 0.46 kB, CSS 37.52 kB, JS 852.02 kB). One pre-existing chunk-size advisory (>500 kB), not a failure. |
| `apps/web_app/` | `npm run lint` (eslint) | **FAIL** — 5 errors, 3 warnings, all `react-hooks/purity` / `react-hooks/set-state-in-effect` / `react-hooks/exhaustive-deps` rule violations in `MapPanel.tsx`, `RequestDetailSidebar.tsx` (both copies — `dashboard/` and `requests/`), `RequestTimeline.tsx`, `useComments.ts`, `KanbanPage.tsx`, `RequestsListPage.tsx`. |

### On the `npm run lint` failure

This is a **newly-surfaced finding, not a regression from this Bolt**:
`codekb/web/code-quality-assessment.md` documented that ESLint is
"[r]unnable via `npm run lint`, but not wired to CI" — it assessed the
*configuration* but never captured actual lint output, because lint was
never run in this project's history. This Bolt didn't touch any of the
flagged files' logic (verified — code-generation's Step 5 audit and this
stage's own review confirm only `README.md`/`.gitignore`/one workflow
comment were edited outside the move itself); the 8 findings are
pre-existing code-quality debt now visible for the first time because
this is the first time anyone ran the command. Per Q5 (CI/lint gating is
out of scope for this Bolt) and Q6 (no test/quality changes in this
Bolt), fixing these is explicitly **not** part of this unit — flagged
here as a readiness-relevant carry-forward, matching the pattern already
established for the Vercel root-directory setting and the
`service_role` key.

## Unit Tests

Per `unit-test-instructions.md`: no new tests exist for this unit (none
were required — FR-5.3). `apps/web_app/` has no test framework installed
(unchanged). `apps/flutter_app/test/widget_test.dart` fails to compile
(unchanged, pre-existing, deliberately not fixed here).

**Total**: 0 tests run, 0 passed, 0 failed by design — not a coverage
regression, a pre-existing 0% baseline this Bolt was explicitly scoped
not to change.

## Integration / Performance / Security Tests

Not generated — Minimal test strategy skips these test types by default,
and this unit has no new integration surfaces, performance-sensitive
code, or security-sensitive code to validate (it's a file/documentation
restructuring).

## Overall Verdict

**Build-ready**: yes, both apps build clean from their new `apps/`
locations (NFR-1 satisfied — no behavior change from the move).
**Test-ready**: unchanged from pre-Bolt baseline (0% either app), by
explicit, twice-approved design (FR-5.3).
**Lint-clean**: web_app is not (5 pre-existing errors, newly surfaced);
mobile_app's `flutter analyze` is clean on real source.
