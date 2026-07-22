# Code Summary — `monorepo-restructure`

> Unit: `monorepo-restructure` · Scope: `refactor` · Intent:
> `260721-monorepo-restructure`. Structural repository restructuring + docs;
> no application business-logic changes (NFR-1 honored). All 10 plan steps
> executed in order. Working tree left uncommitted (no `git add`/`commit`
> per approved Q3).

## Outcome at a glance

- Both required verifications **PASSED**:
  - `flutter analyze` (apps/flutter_app): clean except the one pre-existing,
    deliberately-excluded broken template test (`test/widget_test.dart`).
  - `npm run build` (apps/web_app): exit 0, clean production build.
- 0 files dropped in either move (verified path-by-path against pre-move
  inventory).
- Root duplicate removed; both `.p8` credential files handled (one relocated
  out-of-repo, one confirmed gitignored). No credential contents were ever
  printed, logged, or written to any artifact (NFR-4).

## Files moved (Steps 2–3)

- `mobile/` → `apps/flutter_app/` — 15,643 files, whole-directory move,
  structure preserved, no content edits. Post-move path-by-path check: 0
  missing.
- `web/` → `apps/web_app/` — 16,415 files, whole-directory move, structure
  preserved, no content edits. Post-move path-by-path check: 0 missing.

(Post-verification file counts are higher than the pre-move counts because
`flutter pub get` regenerated `.dart_tool/` and `npm install` confirmed
`node_modules/`; no original file was lost — the diff checked for *drops*,
not raw counts.)

## Files deleted (Step 4 — stale root duplicate)

Verified stale before deletion: root `src/` had no unique source file vs.
`apps/web_app/src/` (only a stray `.DS_Store`), `apps/web_app/src/` carried
additional newer files, and all config files + `public/` were byte-identical.
Deleted from the workspace root:

`src/`, `public/`, `package.json`, `package-lock.json`, `vite.config.ts`,
`tsconfig.json`, `tsconfig.app.json`, `tsconfig.node.json`, `index.html`,
`eslint.config.js`, `vercel.json`, `.env.example`.

## Files edited (Steps 5–6)

- `/.gitignore` — rewrote `mobile/*` rules to `apps/flutter_app/*` and
  `web/*` rules to `apps/web_app/*`; added `*.p8` under the secrets section.
- `apps/flutter_app/.github/workflows/deploy-ios.yml` — added a comment
  above the "Upload to TestFlight" step documenting that the key is supplied
  via the **existing** `APPSTORE_API_PRIVATE_KEY` GitHub Actions secret and
  must not be committed. No secret name was invented — the workflow already
  reconstructs `AuthKey_K44R29RA89.p8` from that secret at runtime, so
  removing the in-repo key breaks nothing.

## Files created (Steps 7–8)

- `packages/contracts/README.md` — states the directory is documentation
  only, never Dart/TS runtime code, no generated clients.
- `packages/contracts/supabase-surface.md` — table of every shared Supabase
  object (table / rpc / edge-function) with purpose, consumers
  (flutter_app / web_app / both), and a representative primary file per
  consuming app. Sourced from `codekb/{mobile,web}/api-documentation.md`.
  Captures the `update_request_status` signature difference (mobile 2-arg vs.
  web 3-arg), lists `set-mission-outcome` once under Edge Functions per
  FR-3.1, and separates backend-only functions neither client invokes.
- `README.md` (root) — replaced with a full repo overview: both apps and
  their purpose, prerequisites, per-app install/run/test/build commands (real
  `flutter …` / `npm …` commands), env config per app, folder structure
  (apps/packages/docs/supabase), the dependency rule, and pointers to each
  app's README.
- `apps/web_app/README.md` — replaced the Vite-starter boilerplate with real
  project content (what it is, personas, stack, env vars, npm scripts, deploy
  note, internal structure).
- `docs/adr/0001-apps-directory-layout.md` — Context / Decision / Consequences
  / Alternatives Rejected for the `apps/` nesting decision.
- `docs/adr/0002-packages-contracts-docs-only.md` — same 4 sections for the
  docs-only `packages/` convention.

## Credential handling (Step 6, NFR-4)

- `AuthKey_K44R29RA89.p8` — was at the **workspace root** (see deviation
  below), NOT inside `mobile/`. Relocated out of the repository entirely to
  `~/Documents/carros-mik-dundee-secrets/AuthKey_K44R29RA89.p8`. No longer
  present anywhere in the repo working tree. Its contents were never read or
  printed.
- `AuthKey_5845VRXS8H.p8` — inside `mobile/`, moved with the app to
  `apps/flutter_app/`. Left in place. Confirmed still ignored post-move:
  `git check-ignore -v apps/flutter_app/AuthKey_5845VRXS8H.p8` →
  `apps/flutter_app/.gitignore:49:AuthKey_*.p8` (exit 0). Also covered by the
  new root `*.p8` rule.
- New root `*.p8` rule confirmed active: `git check-ignore -v foo.p8` →
  `.gitignore:7:*.p8` (exit 0).

## Step 9 — Verification output (substitutes for new test files per FR-5.3)

### `flutter analyze` (from `apps/flutter_app/`, after `flutter pub get`)

Flutter 3.35.4 • stable. `flutter pub get` → "Got dependencies!" (69 packages
have newer versions available, incompatible with constraints — pre-existing,
not touched). `flutter analyze`:

```
Analyzing flutter_app...
  error • The name 'MyApp' isn't a class • test/widget_test.dart:16:35 • creation_with_non_type
1 issue found. (ran in 3.9s)
```

This is the single, **pre-existing** error in the default Flutter counter
template test — the exact broken `widget_test.dart` that RE documented and
that FR-5.3 deliberately excludes and moves as-is. The application `lib/`
source produced **zero** analyzer issues. No new issue was introduced by the
move (NFR-1 satisfied).

### `npm run build` (from `apps/web_app/`, after `npm install`)

Node v26.3.0 / npm 11.16.0. `npm install` → "up to date, audited 200
packages" (1 high-severity advisory + an `fsevents` install-script note —
both pre-existing, not introduced by this change). `npm run build`
(`tsc -b && vite build`):

```
vite v8.0.16 building client environment for production...
✓ 772 modules transformed.
dist/index.html                   0.46 kB │ gzip:   0.30 kB
dist/assets/index-BMNJC3Ja.css   37.52 kB │ gzip:   7.46 kB
dist/assets/index-DxqkXxUK.js   852.02 kB │ gzip: 236.71 kB
✓ built in 275ms
(!) Some chunks are larger than 500 kB after minification. [pre-existing advisory]
```

TypeScript type-check + production build both succeeded (exit 0). The
chunk-size note is a pre-existing advisory, not a move regression.

## Step 10 — File-count / cleanup diff

- Every pre-move `mobile/` file exists at `apps/flutter_app/` — missing count: **0**.
- Every pre-move `web/` file exists at `apps/web_app/` — missing count: **0**.
- Workspace root no longer contains `mobile/`, `web/`, any Step 4 deletion
  entry, or `AuthKey_K44R29RA89.p8` — all confirmed absent.
- New top-level dirs present: `apps/`, `packages/`, `docs/adr/`.
- Only `.p8` remaining in the repo tree: `apps/flutter_app/AuthKey_5845VRXS8H.p8`
  (gitignored).

## Deviations from the plan (with rationale)

1. **`.p8` location.** The plan (Step 6) assumed the file to remove lived at
   the post-move path `apps/flutter_app/AuthKey_K44R29RA89.p8`. In reality
   `AuthKey_K44R29RA89.p8` sat at the **workspace root** and was never inside
   `mobile/`, so the move did not relocate it. I removed it from its actual
   root location instead. The intent (remove that key from the working tree,
   add `*.p8` to gitignore, document the CI-secret path) is fully satisfied;
   only the literal path differed. `AuthKey_5845VRXS8H.p8` was the one inside
   `mobile/` and moved normally.
2. **`.p8` destination — relocated rather than deleted.** The plan allowed
   either. I moved it to `~/Documents/carros-mik-dundee-secrets/` (outside the
   repo) rather than deleting, so whoever owns CI credentials can load it into
   the `APPSTORE_API_PRIVATE_KEY` GitHub Actions secret. RE confirmed the key
   was never committed (empty git history), so no rotation is required
   (FR-2.3).
3. **`apps/flutter_app/README.md` left unchanged.** Per the plan's explicit
   scope, only `apps/web_app/README.md` was de-templated; the flutter README
   was to be "confirmed" only. It makes no path self-references, so no edit
   was needed. It remains the minimal default-Flutter template text — noted
   here as a small residual quality item (not in scope for this Bolt).
4. **No Step 5 path fixes were required in the workflows / vercel.json.** The
   audit found no `mobile/`/`web/` repo-path strings that the move breaks:
   `apps/flutter_app/.github/workflows/*.yml` reference only an absolute
   `~/.appstoreconnect/...` path, and `apps/web_app/vercel.json` contains only
   a rewrite rule. The only path references updated were the root `.gitignore`
   prefixes. (Not a deviation from intent — recording that the audit came back
   empty for the workflow/vercel targets.)

## Carry-forward flags (from requirements C-4 / Out-of-Scope — not this Bolt)

- **Vercel Root Directory** for `apps/web_app/` must be updated in the Vercel
  dashboard (outside the repo) or the next `main` push will fail to build
  (C-4). Documented in `apps/web_app/README.md` and ADR 0001.
- **`VITE_SUPABASE_SERVICE_ROLE_KEY`** remains a latent risk listed in
  `apps/web_app/.env.example`; flagged in both READMEs as never-populate.
  Dedicated security follow-up recommended (out of scope here).
