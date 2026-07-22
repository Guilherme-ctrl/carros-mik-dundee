# Requirements — Monorepo Restructuring (`260721-monorepo-restructure`)

> Scope: `refactor` · Depth: Minimal · Project type: Brownfield
> Sources: `aidlc/spaces/default/codekb/mobile/*`, `aidlc/spaces/default/codekb/web/*`
> (reused, freshness-verified — see reverse-engineering stage memory.md),
> user's monorepo restructuring brief (chat), and answered questions in
> `requirements-analysis-questions.md`.

## Intent Analysis

The user wants the `carros-mik-dundee` repository to read, unambiguously,
as **two independently-buildable, independently-deployable applications**
sharing one repo — not a mixed Flutter/React project — organized internally
as **feature-based modular monoliths** (no microservices, no forced Clean
Architecture where the codebase doesn't already call for it).

Reverse engineering found the underlying goal is **already substantially
met**: `mobile/` (Flutter, Clean Architecture, feature-first) and `web/`
(React+Vite, feature-sliced, hook-centric) are already fully independent
packages — separate deps, separate build tooling, separate (if uneven) CI,
separate deploy targets, no cross-imports. What is genuinely missing is:

1. The specific `apps/<name>` nesting convention the user asked for.
2. A convention for what belongs in a shared, framework-agnostic `packages/`
   directory (currently nothing is shared, but both apps independently
   assume the same Supabase schema/RPC surface).
3. Two structural hazards RE found that actively undermine "safe repo to
   collaborate in" — a real credential sitting unprotected, and a stale
   duplicate app copy at the workspace root — which the user chose to
   remediate as part of this same body of work (Q2).
4. Root-level documentation of the repo-as-a-whole (this requirements set,
   plus the ADRs and root README the brief asks for).

Explicitly **not** the goal (per the user's brief and per scope `refactor`):
inventing new features, rewriting either app's internal architecture,
introducing shared Dart/TypeScript business logic, or forcing test/CI
parity between the two apps in this pass (Q5, Q6).

## Functional Requirements

### FR-1 — Physical directory restructuring

- **FR-1.1**: `mobile/` MUST be moved to `apps/flutter_app/` preserving all
  file contents, git history awareness (this repo has zero commits, so this
  is a plain move, not a history-preserving `git mv` concern), and internal
  relative paths (`android/`, `ios/`, `pubspec.yaml`, `.github/workflows/`
  all move as a unit).
- **FR-1.2**: `web/` MUST be moved to `apps/web_app/` preserving all file
  contents and internal relative paths (`vercel.json`, `.env.example`,
  `.github/workflows/` if any move as a unit).
- **FR-1.3**: Every path reference that assumes the old location MUST be
  updated: `deploy-android.yml` / `deploy-ios.yml` working-directory /
  paths-filter triggers (if any), `vercel.json` / Vercel project root
  directory setting (documented as a manual dashboard step — Vercel project
  settings aren't in-repo), any `.gitignore` rules scoped to `mobile/*` or
  `web/*`.
- **FR-1.4**: The **stale duplicate web app currently at the workspace
  root** (`src/`, `package.json`, `package-lock.json`, `vite.config.ts`,
  `tsconfig*.json`, `index.html`, `public/`, `eslint.config.js`) MUST be
  deleted — `apps/web_app/src/` (moved from `web/src/`) is authoritative
  and strictly newer/more-complete per the RE diff (Q2, decision: fix both
  now).
- **Acceptance (BDD)**:
  ```gherkin
  Given the pre-restructure repo with mobile/ and web/ at the root
  When the restructuring Bolt completes
  Then apps/flutter_app/ contains everything that was in mobile/, byte-identical
  And apps/web_app/ contains everything that was in web/, byte-identical
  And no mobile/ or web/ directory remains at the workspace root
  And no stale duplicate src/, package.json, vite.config.ts, etc. remain at the workspace root
  And `flutter build` (or `flutter analyze`) succeeds from apps/flutter_app/
  And `npm run build` succeeds from apps/web_app/
  ```

### FR-2 — Security remediation (Q2)

- **FR-2.1**: The workspace root `.gitignore` MUST gain a rule covering
  `*.p8` (defense in depth) before any file in the repo is staged.
- **FR-2.2**: `AuthKey_K44R29RA89.p8` MUST be removed from the tracked
  working tree location (moved out of the repo entirely, per the
  project's `Forbidden` rule — CI secret store or local-only, documented
  in the relevant deploy workflow's README/comments as "supply via GitHub
  Actions secret, see `deploy-ios.yml`").
- **FR-2.3**: This requirement does not cover key **rotation** — RE found
  the key was never committed (git history is empty), so rotation is not
  required; only removal from the working tree + the `.gitignore` rule are
  in scope.
- **Acceptance**: `git check-ignore -v '*.p8'` exits 0 (ignored); the
  `.p8` file no longer exists inside the repository working tree (moved
  to an out-of-repo secrets location, referenced by path/secret name in
  the deploy workflow docs, not by literal presence in-tree).

### FR-3 — Shared contracts directory (Q3)

- **FR-3.1**: `packages/contracts/` MUST be created containing a
  hand-written, documentation-only reference of the Supabase surface both
  `apps/flutter_app/` and `apps/web_app/` independently call: tables (with
  the columns each app actually reads/writes, drawn from the existing
  `code-structure.md`/`architecture.md` codekb artifacts), RPCs
  (`update_request_status`, `upsert_car_location`, `assign_car_to_request`,
  `reassign_car`, etc.), and
  Edge Functions (`set-mission-outcome`, `create-user`, `list-users`,
  `update-user-role`, `deactivate-user`). Note: `set-mission-outcome` is an
  Edge Function only (no RPC by that name exists in either app's API
  surface per the codekb) — list it once, under Edge Functions.
- **FR-3.2**: `packages/contracts/` MUST NOT contain executable code,
  generated clients, or anything importable by either app — it is
  reference documentation only for this pass (generated-client tooling is
  explicitly deferred, not part of this refactor).
- **Acceptance**: a developer can open `packages/contracts/` and identify,
  for any RPC/Edge Function/table both apps touch, which files in each app
  call it — without opening either app's source.

### FR-4 — Root documentation

- **FR-4.1**: A root `README.md` MUST describe: repo overview, the two
  applications and their purpose, prerequisites, how to install/run/test/
  build each app independently, environment configuration per app, folder
  structure, the dependency rule (no `apps/flutter_app` ↔ `apps/web_app`
  imports; `packages/` is docs-only), and where to find each app's own
  README.
- **FR-4.2**: Each app MUST retain (or gain, if missing) its own README at
  `apps/flutter_app/README.md` and `apps/web_app/README.md` covering
  app-specific setup — `mobile/README.md` already exists (16 lines,
  minimal) and moves with FR-1.1; `web/README.md` is the unmodified Vite
  starter template per RE and should be replaced with real content as part
  of this move.
- **FR-4.3**: At least one ADR MUST be written under `docs/adr/` recording
  the decision to keep `mobile`/`web` as independent apps under `apps/`
  rather than merging them, including the alternatives considered (per
  Inception phase guardrails: Context, Decision, Consequences, Alternatives
  Rejected).
- **Acceptance**: root `README.md` contains all sections listed in FR-4.1;
  `apps/flutter_app/README.md` and `apps/web_app/README.md` both exist and
  are non-template (i.e. `apps/web_app/README.md` no longer reads
  "React + TypeScript + Vite" starter boilerplate); `docs/adr/` contains
  ≥1 file with explicit `## Context`, `## Decision`, `## Consequences`, and
  `## Alternatives Rejected` headings.

### FR-5 — Explicitly out of scope for this Bolt (Q4, Q5, Q6)

- **FR-5.1**: No root-level command runner (Makefile/Taskfile/root
  `package.json`) is introduced in this pass. Root `README.md` (FR-4.1)
  documents each app's own commands instead.
- **FR-5.2**: No CI/CD pipeline changes. `mobile/`'s existing
  manual-dispatch-only workflows and `web/`'s absence of CI are carried
  forward unchanged (paths updated per FR-1.3 only insofar as needed for
  the move to not break them).
- **FR-5.3**: No test changes. `apps/flutter_app/test/widget_test.dart`
  moves as-is (still non-compiling, per RE finding); no new tests are
  authored in either app as part of this Bolt.

## Non-Functional Requirements

- **NFR-1 (Correctness)**: The move MUST NOT change either app's runtime
  behavior. No source-level logic changes beyond path/import updates
  strictly required by the move itself.
- **NFR-2 (Independence)**: After the move, `apps/flutter_app/` and
  `apps/web_app/` MUST remain buildable/testable/deployable independently
  — no new cross-directory dependency is introduced. `packages/contracts/`
  is documentation, not a build dependency of either app.
- **NFR-3 (Traceability)**: Every directory move and every deleted file
  (the stale root duplicate) MUST be identifiable in the migration map
  produced by the next stage (Functional Design), so the change is
  reviewable path-by-path.
- **NFR-4 (Security)**: No credential value MUST be printed, logged, or
  written into any AI-DLC artifact (audit log, requirements, memory.md)
  in cleartext. FR-2 refers to the `.p8` key only by filename, never by
  content.

## Constraints

- **C-1**: Zero commits exist in this repository — there is no git history
  to preserve across the move; "preserve history" concerns that would
  normally apply to `git mv` in an established repo do not apply here.
- **C-2**: Scope is `refactor` (Minimal depth) — per `org.md`, no new test
  floor is required and the existing suite only needs to "remain green";
  per this stage's Q6 answer, the team explicitly chose not to touch tests
  at all in this Bolt, overriding `team.md`'s softer "should raise local
  coverage" guidance for this specific pass.
- **C-3**: `ci-pipeline` (stage 3.7) is SKIPPED for this intent's scope
  grid; Q5 confirmed CI changes stay out of this Bolt, consistent with
  that skip (no scope override needed).
- **C-4**: Vercel's project root-directory setting for `web/`'s
  git-integration deploy lives outside this repo (Vercel dashboard) and
  cannot be changed by this workflow — it must be updated manually by
  whoever has Vercel project access once `apps/web_app/` lands, or the
  next `main` push will fail to build. This MUST be called out explicitly
  in the completion summary / outcomes so it isn't missed.

## Assumptions

- **A-1**: The `.p8` key's *destination* (GitHub Actions secret vs. a
  local secrets manager) is left to whoever owns CI credentials; this
  workflow removes it from the working tree and documents the expected
  secret name/reference in `deploy-ios.yml`, but does not itself provision
  a GitHub Actions secret (that requires repo-admin access this workflow
  doesn't have).
- **A-2**: `apps/` and `packages/` are the only new top-level directories
  needed; `supabase/` stays exactly where it is (already a sibling,
  already treated as shared backend context per the prior reverse-
  engineering intent's recorded scope override).
- **A-3**: "Independent CI/CD pipeline per app" (from the user's brief) is
  satisfied structurally by the apps living in separate `apps/*`
  directories with their own existing (if uneven) workflow files — actual
  pipeline authoring/hardening is deferred per Q5, not silently dropped.

## Out of Scope

- New features or business logic in either app.
- Any shared Dart/TypeScript code between `apps/flutter_app` and
  `apps/web_app`.
- Generated API clients/types in `packages/contracts/` (docs-only for now).
- Root command runner (Makefile/Taskfile/root package.json).
- CI/CD pipeline creation or hardening.
- Test suite creation, repair, or coverage improvement.
- `service_role` key found in `web/.env.local` — already gitignored and
  unreferenced in code per RE; carried forward as a documented risk in the
  moved app's own quality notes, not an action item for this Bolt (it was
  not raised in Q2, which scoped only the `.p8` key and the stale
  duplicate).

## Open Questions

- None blocking — all six clarifying questions were answered without
  ambiguity or contradiction. Two items are flagged forward for whoever
  picks up the deferred follow-ups (not blocking this Bolt):
  - Confirm Vercel's project root directory setting is updated post-merge
    (C-4) — otherwise the next `web/` deploy breaks.
  - `web/.env.local`'s `VITE_SUPABASE_SERVICE_ROLE_KEY` remains an
    unaddressed latent risk (Out of Scope) — worth a dedicated
    security-patch-scoped follow-up.
