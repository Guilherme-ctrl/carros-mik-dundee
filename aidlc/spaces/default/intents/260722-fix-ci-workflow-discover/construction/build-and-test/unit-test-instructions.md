# Unit Test Instructions — `fix-ci-workflow-discovery`

> Test strategy: Minimal (bugfix scope default). This unit changes only
> CI YAML configuration — there is no application code to unit-test, and
> requirements.md explicitly scopes verification as YAML validation +
> manual structural review (Constraint C-1 / Q3), not a test suite. This
> file documents that verification, in place of unit tests, per the same
> precedent already established and approved in the prior intent's
> code-generation stage.

## What "testing" means for this unit

There is no unit-test framework applicable to GitHub Actions workflow
YAML in this project. The equivalent checks are:

1. **YAML syntax validity** — both files parse (see build-instructions.md).
2. **Path-resolution correctness** — every relative path in both files
   was manually re-walked against the RE-identified path list
   (`codekb/carros-mik-dundee/architecture.md` § CI/CD Architecture) and
   the code-summary.md's verification table, confirming each resolves
   correctly from the new root location. Already done at code-generation
   and re-confirmed by the architecture reviewer.
3. **No unintended file changes** — confirmed `apps/web_app/` and every
   file under `apps/flutter_app/` other than the moved `.github/`
   directory are untouched (architecture reviewer confirmed no mtime
   overlap).

## What cannot be tested from this environment

Whether GitHub Actions actually discovers and can run these workflows
post-push. That requires the change to reach GitHub — recorded as a
known limitation, not silently assumed to pass.
