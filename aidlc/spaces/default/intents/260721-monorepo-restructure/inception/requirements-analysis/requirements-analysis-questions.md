# Requirements Analysis — Clarifying Questions

> Intent: `260721-monorepo-restructure` (scope: refactor, depth: Minimal)
> Source context: reverse-engineered codekb for `mobile/` and `web/`
> (reused from `260720-codebase-mapping`), plus the user's detailed monorepo
> restructuring brief.

Reverse engineering already found that **`mobile/` (Flutter) and `web/`
(React+Vite) are already physically separate top-level packages** — the
main gap against the brief's reference tree is naming/nesting (`apps/
flutter_app`, `apps/web_app`) and the supporting scaffolding (packages/,
docs/adr, root command runner, CI). RE also surfaced two urgent findings
unrelated to the physical layout: an unmitigated Apple `.p8` signing key
at the workspace root, and a stale duplicate copy of the `web/` app also
sitting at the workspace root. Both need a decision before code generation.

## Question 1: Physical directory move

`mobile/` and `web/` are already independent top-level packages, each with
its own deps/build/tests/CI already. The brief's reference tree nests them
under `apps/flutter_app/` and `apps/web_app/`.

A: Nest them — `git mv mobile apps/flutter_app`, `git mv web apps/web_app`. Matches the brief's reference tree exactly; touches CI workflow paths, Vercel root directory setting, and any IDE-local run configs.
B: Keep `mobile/` and `web/` at the root as-is — they already satisfy "physically separate, independent build/test/deploy"; nesting is cosmetic here and adds move-related breakage risk (Vercel root dir, Xcode/Android absolute refs, GH Actions working-directory) for no functional gain.
C: Keep them at the root for this Bolt, but document the `apps/` nesting as a follow-up ADR/ticket rather than doing it now.
X. Other (please specify)

[Answer]: A — Mover para apps/flutter_app e apps/web_app.

## Question 2: Critical security findings — in scope or separate?

RE flagged two CRITICAL/HIGH items outside the "reorganize by feature"
scope: (1) `AuthKey_K44R29RA89.p8` — a real Apple/App Store Connect signing
key at the workspace root, untracked and **not covered by any `.gitignore`
rule** (a `git add -A` would commit it); (2) a full stale duplicate of the
`web/` app (`src/`, `package.json`, `vite.config.ts`, etc.) at the
workspace root, superseded by `web/`.

A: Fix both now, as part of this Bolt — add `.gitignore` rules (`*.p8`, and confirm the duplicate root files are excluded or removed), move/gitignore the `.p8` key, and delete the stale root duplicate (git history is empty, so nothing is lost).
B: Fix only the `.gitignore`/`.p8` exposure now (highest severity — a real credential); leave the stale duplicate app removal as a separate follow-up decision.
C: Flag both in the requirements as "must fix before first commit" but leave remediation to a separate, immediate manual step outside this workflow (matches the project's `Forbidden` rule: never commit a signing key without a `.gitignore` rule first).
X. Other (please specify)

[Answer]: A — Corrigir os dois agora (gitignore + proteger a chave .p8, e apagar a cópia duplicada obsoleta).

## Question 3: `packages/` — shared contracts now or deferred?

The brief says `packages/` should exist "only when there's something really
shareable" (API contracts, design tokens, docs) — never shared business
logic between Dart and TypeScript. Both apps talk to the same Supabase
backend (same tables/RPCs/edge functions) but there's currently no shared
contract source (no OpenAPI spec, no generated types) — `mobile/` and
`web/` each hand-write their own row-shape assumptions independently.

A: Create `packages/contracts/` now, seeded with a hand-written reference doc of the shared Supabase surface (tables, RPCs, edge functions both apps call) as a documentation-only contract — not generated types yet (that's a bigger, separate effort).
B: Skip `packages/` entirely for this Bolt — there's no generated-code sharing today, and a docs-only contracts folder is process ceremony without present payoff.
C: Create the empty `packages/` directory structure (with a README explaining when to use it) but no content yet — reserves the convention without inventing content.
X. Other (please specify)

[Answer]: A — Criar packages/contracts/ com um documento de referência da superfície Supabase compartilhada.

## Question 4: Root-level command runner

The brief asks for simple root commands (install, run each app, test all,
lint, validate monorepo). Today there's no root runner — `mobile/` uses
`flutter` directly, `web/` uses `npm` directly, no root `package.json`
orchestration exists (the root `package.json`/`vite.config.ts` etc. are
actually the stale duplicate from Question 2, not a real root package).

A: Add a `Makefile` at the root with targets like `make web-install`, `make web-test`, `make mobile-test`, `make mobile-analyze`, `make check` (both) — simplest, no new runtime dependency, standard for polyglot repos.
B: Add a minimal root `package.json` with npm scripts (`npm run web:test`, `npm run mobile:test`, etc.) using `npm-run-all` or plain `&&` chains — keeps everything in one familiar tool for the web-leaning contributor base.
C: Skip a root runner for this Bolt — document the two apps' own commands in the root README instead; add a runner later if the friction is real.
X. Other (please specify)

[Answer]: C — Pular por enquanto; documentar os comandos de cada app no README raiz.

## Question 5: CI/CD changes in scope?

`ci-pipeline` (stage 3.7) is SKIPPED under the `refactor` scope's default
stage grid for this intent. RE found `mobile/`'s CI is manual-dispatch-only
with no analyze/test gate, and `web/` has no CI at all.

A: Include CI changes in this Bolt anyway — add a `web/.github/workflows/ci.yml` (lint + typecheck + build on PR) and add `flutter analyze`/`flutter test` as a gate step to `mobile/`'s existing workflows or a new PR-triggered one. Overrides the scope's default skip because path-based CI separation is core to what "independent pipeline per app" means.
B: Leave CI exactly as-is for this Bolt — restructuring the directories and fixing the debt found is enough scope for one refactor; CI hardening is a separate, explicitly-scoped follow-up (`infra` or `feature` scope) so it gets its own NFR/infra-design treatment rather than being folded in here.
X. Other (please specify)

[Answer]: B — Deixar como está; CI fica para um follow-up com escopo próprio (infra/feature).

## Question 6: Test floor for this Bolt

Both `mobile/` and `web/` currently have ~0% real coverage. `project.md`'s
`Mandated` rule requires an 80% floor for `feature`/`mvp` scope work "going
forward" but explicitly does not retroactively require existing code to
hit it; `team.md` says a Bolt touching untested code "should raise its
local coverage rather than add to the untested surface." This is `refactor`
scope, where the org default is "existing test suite remains green; no new
test floor required" — but the existing `mobile/` test file doesn't even
compile.

A: Fix the one broken thing (mobile/'s default `widget_test.dart` doesn't compile against real code — replace it with a minimal compiling smoke test) but don't add new test scaffolding beyond that; a real test build-out is future feature-scoped work.
B: Fix the broken mobile test AND add a small smoke-test scaffold to both apps (one passing test each, proving the test runner + CI step actually works) so future features have a working floor to build on.
C: Leave tests untouched entirely — this Bolt is about directory/file organization only, testing is explicitly out of scope.
X. Other (please specify)

[Answer]: C — Não mexer em testes; este Bolt é só organização de diretórios/arquivos.
