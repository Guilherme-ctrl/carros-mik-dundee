# Unit Test Instructions — `monorepo-restructure`

> Test strategy: **Minimal** (refactor scope default). Minimal strategy is
> normally "1 test per requirement, happy-path floor per component" — but
> **this unit is explicitly exempt**: requirements.md FR-5.3 (traced to
> Q6, reviewed and approved twice — at Requirements Analysis by
> product-lead-agent, and re-affirmed as constraint C-2) states this Bolt
> introduces zero new business logic and deliberately adds no tests. This
> file documents how to run each app's EXISTING test tooling, not new
> tests written for this unit — there is nothing new here to test.

## `apps/flutter_app/`

### Existing state (unchanged by this Bolt)
`test/widget_test.dart` is the unmodified Flutter counter-app template —
it references `MyApp`, a class that doesn't exist in this codebase (the
real root widget is `AppWidget`). It does not compile. This was true
before the move (documented in `codekb/mobile/code-quality-assessment.md`)
and remains true after — FR-5.3 explicitly excludes fixing it in this
Bolt.

### How to run (for the record — will fail, as expected)
```bash
cd apps/flutter_app
flutter test
```
Expected: compile error on `test/widget_test.dart:16` (`MyApp` isn't a
class). This is the pre-existing condition, not a regression.

### Coverage target
None set for this Bolt (0% real coverage, unchanged). A future
`feature`/`mvp`-scoped Bolt touching `mobile/` code is expected to raise
local coverage per `team.md`'s standing guidance — out of scope here.

## `apps/web_app/`

### Existing state (unchanged by this Bolt)
No test framework is installed (`codekb/web/code-quality-assessment.md`
confirms zero test files, no vitest/jest/playwright in `package.json`, no
`test` npm script). This restructuring did not add one.

### How to run
No test command exists yet — there is nothing to run. `npm run build`
(see build-instructions.md) is the only current automated verification.

### Coverage target
None set for this Bolt (0% coverage, unchanged), for the same reason as
`apps/flutter_app/` above.

## Why this deviates from the Minimal-strategy default

The Minimal test strategy's "requirement-driven, ~5-15 tests" guidance
targets units that implement new requirements with testable behavior.
This unit's 5 FR groups are entirely structural (file moves, deletions,
documentation) — `requirements.md`'s own acceptance criteria for those FRs
are verification checks (build success, file-presence checks,
`git check-ignore` exit codes), not unit-testable business behavior. Those
checks are executed in `build-test-results.md` instead. This is the same
reasoning already applied and approved at code-generation (see that
stage's plan note) — not a new decision introduced here.
