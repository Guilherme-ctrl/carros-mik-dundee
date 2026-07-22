# Build Instructions — `fix-ci-workflow-discovery`

> This unit changes only `.github/workflows/*.yml` (CI configuration) —
> there is no application build step for this unit itself. These
> instructions cover (1) validating the changed workflow files, and (2)
> a regression sanity build of both apps, to prove the CI-relocation fix
> didn't disturb anything outside `.github/`.

## Validating the workflow files

```bash
python3 -c "import yaml; yaml.safe_load(open('.github/workflows/deploy-android.yml')); yaml.safe_load(open('.github/workflows/deploy-ios.yml')); print('valid')"
```
Expected: `valid`, no exception.

True end-to-end validation (workflows appearing in GitHub's Actions tab,
a manual `workflow_dispatch` actually succeeding) requires pushing to
GitHub — outside this local environment's reach (requirements.md
Constraint C-1). Neither `act` nor `actionlint` is installed locally
(confirmed at Requirements Analysis, Q3).

## Regression sanity check (both apps, unaffected by this fix)

```bash
cd apps/flutter_app && flutter analyze
cd apps/web_app && npm run build
```
Expected: identical results to the prior intent's `build-test-results.md`
— this fix touched nothing under `apps/`, so no change is expected here.
This is a sanity check, not new verification work for this unit.

## Troubleshooting

If workflow YAML fails to parse: check indentation of the newly-added
`defaults:` block — it must sit at the job-body level (same indentation
as `runs-on:`), not nested under `steps:`.
