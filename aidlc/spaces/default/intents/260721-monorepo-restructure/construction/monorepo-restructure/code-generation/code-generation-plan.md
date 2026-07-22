# Code Generation Plan — `monorepo-restructure`

> Unit: `monorepo-restructure` (single unit, whole-Bolt scope)
> Traces to: `inception/requirements-analysis/requirements.md`,
> `construction/monorepo-restructure/functional-design/*` (READY per
> architecture-reviewer-agent, 2nd pass)

**Test files note (deviation from the default plan template):** this
stage's default checklist mandates test-file steps. Requirement FR-5.3
(traced to Q6, already reviewed and approved by the product-lead-agent at
Requirements Analysis, and re-affirmed as constraint C-2) explicitly
excludes test changes from this Bolt — it introduces zero new business
logic, so there is nothing new to unit-test; the existing broken
`widget_test.dart` moves as-is, unmodified, per FR-5.3. This plan
substitutes **build/analyze verification steps** (Step 9) for new test
files, which is what FR-1's own acceptance criteria call for. This is a
requirements-level decision, not a plan-level shortcut — flagging it here
per stage-protocol so it's visible before generation starts, not buried.

## Steps

- [x] **Step 1 — Pre-flight check** (FR-1, business-logic-model.md Step 1)
  Confirm `apps/`, `packages/`, `docs/adr/` don't exist yet at the
  workspace root. Confirm current file inventory of `mobile/` and `web/`
  (file count) to diff against post-move.

- [x] **Step 2 — Move `mobile/` → `apps/flutter_app/`** (FR-1.1)
  Move every file/directory under `mobile/` to `apps/flutter_app/`,
  preserving structure. No content edits.

- [x] **Step 3 — Move `web/` → `apps/web_app/`** (FR-1.2)
  Move every file/directory under `web/` to `apps/web_app/`, preserving
  structure. No content edits.

- [x] **Step 4 — Delete the stale root duplicate** (FR-1.4, R5)
  Delete workspace-root `src/`, `package.json`, `package-lock.json`,
  `vite.config.ts`, `tsconfig.json`, `tsconfig.app.json`,
  `tsconfig.node.json`, `index.html`, `public/`, `eslint.config.js`,
  `vercel.json`, `.env.example` — confirmed byte-identical-or-older
  duplicates of `apps/web_app/`'s copies (see business-logic-model.md's
  architecture-review correction).

- [x] **Step 5 — Path-reference audit** (FR-1.3)
  Check `apps/flutter_app/.github/workflows/*.yml` and
  `apps/web_app/vercel.json` for any literal `mobile/`/`web/` path
  strings that the move breaks; fix any found. Confirm `.gitignore` rules
  scoped to `mobile/*`/`web/*` (root-level, if any) are updated to
  `apps/flutter_app/*`/`apps/web_app/*`.

- [x] **Step 6 — Security: `.p8` remediation** (FR-2.1, FR-2.2, R6, R7, R9)
  Add `*.p8` to the root `.gitignore`. Remove
  `apps/flutter_app/AuthKey_K44R29RA89.p8` (post-move path) from the
  working tree; add a comment in `apps/flutter_app/.github/workflows/
  deploy-ios.yml` noting the key must be supplied via a GitHub Actions
  secret (do not fabricate a secret name not already referenced by the
  workflow). Confirm `apps/flutter_app/AuthKey_5845VRXS8H.p8` (R9) is
  still covered by the existing `AuthKey_*.p8` rule in
  `apps/flutter_app/.gitignore` post-move — no action needed beyond the
  move itself, just a verification check.

- [x] **Step 7 — `packages/contracts/`** (FR-3.1, FR-3.2, R2, R13)
  Create `packages/contracts/README.md` (R12: states docs-only, no
  Dart/TS runtime code, ever) and a Supabase surface reference doc
  (table: name, kind, purpose, consumers, `primary_files` per consumer —
  R13) sourced from `codekb/mobile/api-documentation.md` and
  `codekb/web/api-documentation.md`.

- [x] **Step 8 — Documentation** (FR-4.1, FR-4.2, FR-4.3, R10, R11)
  - Root `README.md` (repo overview, both apps, prerequisites, per-app
    install/run/test/build, env config, folder structure, dependency
    rule, pointers to each app's README).
  - Replace `apps/web_app/README.md`'s Vite-starter boilerplate with real
    content (setup, env vars, scripts).
  - Confirm `apps/flutter_app/README.md` still reads correctly post-move
    (update any path references it makes to itself).
  - `docs/adr/0001-apps-directory-layout.md` (Context/Decision/
    Consequences/Alternatives Rejected — the `apps/` nesting decision).
  - `docs/adr/0002-packages-contracts-docs-only.md` (same 4 sections —
    the packages/ convention decision, no shared Dart/TS runtime code).

- [x] **Step 9 — Verification (substitutes for new test files, see note above)**
  Run `flutter analyze` (or `flutter pub get && flutter analyze` if
  needed) from `apps/flutter_app/` and `npm install && npm run build`
  from `apps/web_app/`. Both MUST succeed with no source-logic changes
  (NFR-1). Record actual command output in `code-summary.md`, not just
  "passed" — this is the closest thing this Bolt has to a test result.

- [x] **Step 10 — File-count diff** (R4)
  Confirm every file present in `mobile/`/`web/` pre-move exists at the
  new location post-move (no silent drops). Confirm workspace root no
  longer contains `mobile/`, `web/`, or any of the Step 4 deletion list.

No database migrations, no API/endpoint layer changes, no new
configuration beyond what Steps 6–8 create — this unit is a structural
move plus documentation, per functional-design.md's explicit scoping.
