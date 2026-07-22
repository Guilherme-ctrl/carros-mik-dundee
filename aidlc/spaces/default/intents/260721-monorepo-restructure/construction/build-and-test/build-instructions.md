# Build Instructions — `monorepo-restructure`

> Consumes `construction/monorepo-restructure/code-generation/code-generation-plan.md`
> and `code-summary.md`. Verifies the two apps still build cleanly from
> their new `apps/` locations post-restructure (NFR-1).

## `apps/flutter_app/` (Flutter)

### Dependency installation
```bash
cd apps/flutter_app
flutter pub get
```

### Environment setup
Compile-time config via `--dart-define` (no `.env` file) — see
`dart-define.example` at the app root for the full variable list
(`SUPABASE_URL`, `SUPABASE_ANON_KEY`, `GOOGLE_MAPS_API_KEY`, `SENTRY_DSN`).
Copy to `dart-define.local` for local runs (already gitignored).

### Build commands
```bash
flutter analyze                      # static analysis — must be clean on lib/
flutter build appbundle --debug      # Android, local sanity build
flutter build ios --debug --no-codesign   # iOS, local sanity build (macOS only)
```
Production builds add `--obfuscate --split-debug-info=<dir>` and the
`--dart-define=...` flags — see `.github/workflows/deploy-android.yml` /
`deploy-ios.yml` for the exact production invocation (those workflows
currently live at `apps/flutter_app/.github/workflows/`, which GitHub
Actions does not auto-discover from a non-root path — a pre-existing
condition unrelated to this move, see `build-and-test-summary.md`).

### Build verification
`flutter analyze` exits 0 (ignoring the one known, deliberately-excluded
`test/widget_test.dart` error — see unit-test-instructions.md) and
`flutter build appbundle --debug` / `flutter build ios ...` complete
without error.

### Troubleshooting
- `flutter pub get` fails on version solving → check `pubspec.lock` moved
  intact with the app (it did — verified in code-generation Step 10).
- iOS build requires macOS + Xcode; Android build requires a JDK — both
  environment prerequisites, not something this restructuring changed.

## `apps/web_app/` (React + Vite + TypeScript)

### Dependency installation
```bash
cd apps/web_app
npm install
```

### Environment setup
Copy `.env.example` to `.env.local` (gitignored) and fill in real values.
**Never populate `VITE_SUPABASE_SERVICE_ROLE_KEY`** — it's listed in
`.env.example` only as a documented anti-pattern, not something the app
reads (see `codekb/web/code-quality-assessment.md` and this repo's
`Forbidden` rule against exposing privileged keys client-side).

### Build commands
```bash
npm run lint     # eslint
npm run build     # tsc -b && vite build
```

### Build verification
`npm run build` exits 0 and produces `dist/`.

### Troubleshooting
- `tsc -b` failures after a fresh clone usually mean a stale
  `node_modules/` — `rm -rf node_modules && npm install`.
- If `vite build`'s chunk-size warning is a concern, it predates this
  restructuring (see code-summary.md) — not introduced by the move.

## Both apps

No root-level build orchestration exists yet (Q4 — deferred, see
requirements.md FR-5.1). Build each app from its own `apps/<name>/`
directory as shown above; there is no cross-app build dependency.
