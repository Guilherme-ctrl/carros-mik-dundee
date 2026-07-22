# Code Summary — fix-ci-workflow-discovery

**Intent**: `260722-fix-ci-workflow-discover` · **Scope**: bugfix · **Stage**: code-generation

## Objective

GitHub Actions only discovers workflows in a repo-ROOT `.github/workflows/`
directory. Both Flutter deploy workflows lived nested under
`apps/flutter_app/.github/workflows/`, so GitHub never saw them. This change
relocates them to the repo root and corrects every path that assumed the
workflow's working directory was the Flutter app root.

## Structural change (file moves)

| Before | After |
| --- | --- |
| `apps/flutter_app/.github/workflows/deploy-android.yml` | `.github/workflows/deploy-android.yml` |
| `apps/flutter_app/.github/workflows/deploy-ios.yml` | `.github/workflows/deploy-ios.yml` |

- Created root `.github/workflows/` (did not exist before).
- Filenames unchanged.
- Removed now-empty `apps/flutter_app/.github/workflows/` and
  `apps/flutter_app/.github/`.
- Nothing staged or committed (working tree left uncommitted, per repo
  convention).

## Content changes

### deploy-android.yml

1. Added job-level `defaults.run.working-directory` to the `build-and-deploy`
   job so all `run:` shell steps execute from the Flutter app root:

   ```diff
      build-and-deploy:
        runs-on: ubuntu-latest
        timeout-minutes: 60
   +    defaults:
   +      run:
   +        working-directory: apps/flutter_app

        steps:
   ```

2. Explicitly prefixed the `releaseFiles:` path in the
   `r0adkll/upload-google-play@v1` step's `with:` block. A job-level
   `defaults.run.working-directory` affects only `run:` shell steps, NOT
   `uses:` action `with:` inputs, so this one path needs the explicit prefix:

   ```diff
        with:
          serviceAccountJsonPlainText: ${{ secrets.GOOGLE_PLAY_SERVICE_ACCOUNT_JSON }}
          packageName: com.mikdundee.carros
   -      releaseFiles: build/app/outputs/bundle/release/app-release.aab
   +      releaseFiles: apps/flutter_app/build/app/outputs/bundle/release/app-release.aab
          track: internal
          status: completed
   ```

### deploy-ios.yml

1. Added the identical job-level `defaults.run.working-directory` block:

   ```diff
      build-and-deploy:
        runs-on: macos-latest
        timeout-minutes: 60
   +    defaults:
   +      run:
   +        working-directory: apps/flutter_app

        steps:
   ```

2. No `with:` path inputs required prefixing. Confirmed by full re-read: the
   two `uses:` steps (`actions/checkout@v4`, `subosito/flutter-action@v2`)
   carry no repo-relative path inputs — checkout takes none, flutter-action
   takes only `flutter-version`/`channel`/`cache`. Every relative path in the
   file lives inside `run:` blocks, which the job-level default already covers.

No build/deploy logic, secret names, action versions, build flags, triggers,
or filenames were changed. No new steps, triggers, or quality gate were added.

## Relative-path verification

Every relative path in both final files, and how each resolves from the new
root location:

### deploy-android.yml

| Path | Step type | Resolves via | Correct? |
| --- | --- | --- | --- |
| `actions/checkout@v4` (no `with:`) | `uses:` | Checks out repo root into `GITHUB_WORKSPACE` | Yes — root checkout is what we want |
| `flutter pub get` (cwd-relative) | `run:` | `defaults.working-directory` → `apps/flutter_app` | Yes |
| `android/app/keystore.jks` | `run:` | `apps/flutter_app/android/app/keystore.jks` | Yes |
| `android/app/google-services.json` | `run:` | `apps/flutter_app/android/app/google-services.json` | Yes |
| `./debug_info_android` (`--split-debug-info`) | `run:` | `apps/flutter_app/debug_info_android` | Yes |
| `debug_info_android/` (sentry upload) | `run:` | `apps/flutter_app/debug_info_android/` | Yes |
| `releaseFiles: apps/flutter_app/build/app/outputs/bundle/release/app-release.aab` | `uses:` `with:` | Explicit prefix from `GITHUB_WORKSPACE` root (default does NOT apply here) | Yes — the one path fixed by explicit prefix |

### deploy-ios.yml

| Path | Step type | Resolves via | Correct? |
| --- | --- | --- | --- |
| `actions/checkout@v4` (no `with:`) | `uses:` | Root checkout into `GITHUB_WORKSPACE` | Yes |
| `subosito/flutter-action@v2` `with:` | `uses:` | No path inputs (version/channel/cache only) | N/A — no path |
| `flutter pub get` | `run:` | `apps/flutter_app` | Yes |
| `./debug_info` (`--split-debug-info`) | `run:` | `apps/flutter_app/debug_info` | Yes |
| `build/ios/archive/Runner.xcarchive/dSYMs/` (sentry) | `run:` | `apps/flutter_app/build/ios/archive/...` | Yes |
| `debug_info/` (sentry) | `run:` | `apps/flutter_app/debug_info/` | Yes |
| `build/ios/ipa/*.ipa` (`altool -f`) | `run:` | `apps/flutter_app/build/ios/ipa/*.ipa` | Yes |

Absolute / home-anchored paths (`$RUNNER_TEMP/...`,
`~/Library/MobileDevice/Provisioning Profiles/`,
`~/.appstoreconnect/private_keys/...`) are unaffected by working directory and
need no change.

## YAML validation

Both final files parsed successfully with `python3 -c "import yaml; ..."`:

```
.github/workflows/deploy-android.yml -> OK; defaults= {'run': {'working-directory': 'apps/flutter_app'}}
.github/workflows/deploy-ios.yml     -> OK; defaults= {'run': {'working-directory': 'apps/flutter_app'}}
```

The `build-and-deploy` job key and the newly inserted `defaults.run.working-directory`
value are confirmed present and well-formed in both.
