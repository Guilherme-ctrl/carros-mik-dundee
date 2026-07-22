# Business Logic Model — `monorepo-restructure`

> This Bolt introduces **no new application business logic** — `mobile/`
> and `web/`'s existing domain behavior (missions, requests, dispatch,
> etc., per `codekb/mobile/business-overview.md` and
> `codekb/web/business-overview.md`) is untouched. The "process" this unit
> executes is the migration itself; that process is modeled here in place
> of application business logic, per requirements FR-1 through FR-4.

## Migration Workflow

The migration is one linear, idempotent-in-intent sequence — each step's
precondition is the previous step's postcondition. No step depends on
application runtime state; all steps operate on the filesystem and repo
metadata only.

```mermaid
flowchart TD
    A[Pre-flight: verify apps/, packages/, docs/adr/ don't yet exist] --> B[Move mobile/ -> apps/flutter_app/]
    B --> C[Move web/ -> apps/web_app/]
    C --> D[Delete stale root duplicate: src/, package.json, package-lock.json, vite.config.ts, tsconfig*.json, index.html, public/, eslint.config.js, vercel.json, .env.example]
    D --> E[Update path references: deploy workflows, .gitignore scoping, any absolute-path configs]
    E --> F[Security: add *.p8 to root .gitignore; remove AuthKey_K44R29RA89.p8 from the working tree]
    F --> G[Create packages/contracts/ with the Supabase surface reference table]
    G --> H[Write root README.md]
    H --> I[Write/replace apps/flutter_app/README.md and apps/web_app/README.md]
    I --> J[Write 2 ADRs under docs/adr/]
    J --> K[Verify: flutter analyze from apps/flutter_app/, npm run build from apps/web_app/]
    K --> L[Leave working tree uncommitted for manual review — Q3]
```

<!-- Text fallback: Sequential pipeline. Pre-flight check, move mobile/ to
apps/flutter_app/, move web/ to apps/web_app/, delete the stale root
duplicate web app, update any path references the move breaks, remediate
the .p8 key exposure, create packages/contracts/, write root and per-app
READMEs, write two ADRs, verify both apps still build from their new
location, and stop without committing so the user can review the diff. -->

## Step Details

### 1. Pre-flight

Confirm `apps/`, `packages/`, and `docs/adr/` do not already exist at the
workspace root (they don't, per the current `ls` of the repo root) — this
is a from-scratch creation, not a merge into existing structure.

### 2–3. Move `mobile/` and `web/`

Plain filesystem moves (`git mv` has no meaningful advantage here — the
repo has zero commits, so there is no history to preserve across the
rename; a plain move followed by a future `git add` produces the same
result). Every file under each directory moves as a unit; no file content
changes as part of the move itself.

**Path-reference audit required after the move** (per FR-1.3), verified
against what RE found in each `code-structure.md`:
- `apps/flutter_app/.github/workflows/deploy-android.yml`,
  `deploy-ios.yml` — no path assumptions beyond the workflow's own
  checkout root; these reference files relative to the Flutter package
  root, which moves with it. No edits needed unless a workflow references
  `mobile/` by literal string (verify at code-generation time).
- `apps/web_app/vercel.json` — Vercel's **project-level** root directory
  setting (dashboard, not in-repo) must change from `web` to
  `apps/web_app` — flagged as constraint C-4 in requirements.md, called
  out again in the completion summary since it can't be automated here.
- `.gitignore` — the workspace-root `.gitignore` (if any rules reference
  `mobile/*` or `web/*` literally) needs the prefix updated; `web/`'s own
  `.gitignore` (covering `.env.local`, per RE) moves with it unchanged.

### 4. Delete the stale root duplicate

Per Q2/FR-1.4 and RE's `web/code-quality-assessment.md` Finding A: the
root-level `src/`, `package.json`, `package-lock.json`, `vite.config.ts`,
`tsconfig.json`, `tsconfig.app.json`, `tsconfig.node.json`, `index.html`,
`public/`, `eslint.config.js` are the *older* snapshot (missing
`notifications/notificationsService.ts`, `useUnreadMessageCounts.ts`,
`PhoneInput.tsx`, `WhatsAppContactButton.tsx`, `shared/utils/`, and ~13
more files per the RE diff). `apps/web_app/src/` (moved from `web/src/`)
is authoritative. Deletion, not a merge — nothing in the stale copy is
newer.

**Correction found at architecture review**: the stale duplicate also
includes root-level `vercel.json` and `.env.example`, byte-identical to
`web/vercel.json` and `web/.env.example` (confirmed via `diff`, zero
output — both files are exact copies, not divergent). These were missing
from RE's original Finding A file list and from FR-1.4's enumeration but
are the same duplication and MUST be deleted in this step too — leaving
them would violate R5 ("deleted in full, not partially archived") and
FR-1.1's acceptance line. `web/.vercel/project.json` confirms Vercel's
actual project root is `web` (`projectName: carros-mik`), so the root
`vercel.json` is dead weight, not a second live config.

### 5–6. Path fixes and security remediation

Security remediation (FR-2) is independent of the move but bundled into
the same Bolt per Q2: add `*.p8` to the root `.gitignore`, then remove
`AuthKey_K44R29RA89.p8` from the working tree (relocate out of the repo;
document the expected secret reference in `apps/flutter_app/.github/
workflows/deploy-ios.yml` per FR-2.2 — do not print or persist the key's
contents anywhere, including this design doc, per NFR-4).

### 7. `packages/contracts/`

One reference document (Q1: summary-table depth), sourced from the
already-verified `codekb/mobile/api-documentation.md` and
`codekb/web/api-documentation.md` — no new discovery needed, this is a
synthesis/cross-reference step over data RE already extracted.

### 8–9. Documentation

Root `README.md`, two app READMEs, two ADRs (Q2) — see `domain-entities.md`
for the document set as content-bearing entities, and `business-rules.md`
for the required-sections invariants each must satisfy.

### 10. Verification

`flutter analyze` (or `flutter pub get && flutter analyze`, since
`apps/flutter_app/` didn't move with a `.dart_tool/` cache) from
`apps/flutter_app/`, and `npm install && npm run build` from
`apps/web_app/` — both MUST succeed post-move with no source changes
beyond what FR-1.3 authorizes. This is the functional proof that NFR-1
(no behavior change) held.

### 11. Stop without committing

Per Q3 — code generation ends with a reorganized, verified, but
**uncommitted** working tree. The user reviews and commits.
