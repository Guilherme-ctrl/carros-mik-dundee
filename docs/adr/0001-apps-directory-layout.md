# ADR 0001 — `apps/` directory layout for the two applications

- Status: Accepted
- Date: 2026-07-21

## Context

The `carros-mik-dundee` repository holds two front-end applications for the
Gincana Mik Dundee dispatch system: a Flutter driver app and a React + Vite
operations dashboard, plus a shared `supabase/` backend. Before this change
they lived as `mobile/` and `web/` at the repository root, alongside a
**stale duplicate** of the web app's build files (`src/`, `package.json`,
`vite.config.ts`, `tsconfig*.json`, `index.html`, `public/`, etc.) also at
the root — a leftover that made the root read ambiguously as "a React project
that also contains a `mobile/` folder" rather than as a repository of two
peer applications.

The goal was for the repository to read, unambiguously, as **two
independently buildable and deployable applications sharing one repo**, with
a clear, conventional home for each and an obvious place for shared,
framework-agnostic material.

The two apps are already fully independent today: separate dependency
manifests, separate build tooling (`flutter build` vs. `vite build`),
separate deploy targets (Google Play / TestFlight vs. Vercel), and no
cross-imports. What was missing was only the *structural* convention that
made that independence legible at a glance.

## Decision

Nest each application under a top-level `apps/` directory with an explicit,
technology-named folder:

- `mobile/`  → `apps/flutter_app/`
- `web/`     → `apps/web_app/`

The move preserves every file and all internal relative paths (`android/`,
`ios/`, `pubspec.yaml`, `vercel.json`, `.github/workflows/`, etc.) as a unit;
no application source logic changes. The stale root-level duplicate of the
web app was deleted as part of the same change (the copy under
`apps/web_app/` is authoritative and strictly newer). `supabase/` stays at
the repository root as a shared sibling of `apps/`.

A sibling `packages/` directory is introduced for shared, framework-agnostic
material (see ADR 0002).

## Consequences

- The repository root now reads as: `apps/` (the two applications),
  `packages/` (shared docs), `supabase/` (shared backend), `docs/`
  (documentation). Each app's technology is named in its folder.
- Each app is still built, tested, and deployed independently from its own
  directory — no root-level command runner or shared build graph is
  introduced. Per-app commands are documented in the root `README.md` and
  each app's own README.
- One external follow-up is required: the Vercel project's **Root Directory**
  setting for `apps/web_app/` lives in the Vercel dashboard (outside this
  repo) and must be updated to `apps/web_app/`, or the next `main` push will
  fail to build.
- The Flutter workflows under `apps/flutter_app/.github/workflows/` moved with
  the app. (GitHub Actions only runs workflows from a repo-root `.github/`
  directory; wiring these into an active pipeline is a separate, deferred
  concern and unaffected by this layout decision.)

## Alternatives Rejected

- **Keep `mobile/` and `web/` flat at the repository root.** Rejected: it
  leaves the root ambiguous (especially with the stale root duplicate) and
  does not express the "two peer applications" intent the restructuring set
  out to make legible.
- **Merge the two front-ends into a single application / shared codebase.**
  Rejected: they target different runtimes (Dart/Flutter vs.
  TypeScript/React) and different audiences (field drivers vs. desk
  operators); there is no shared client code, and forcing one would create
  coupling where independence is desired.
- **Adopt a full monorepo tool (Nx, Turborepo, pnpm workspaces).** Rejected
  as premature: a build-graph/orchestration tool solves problems this repo
  does not have (shared JS/TS packages, cross-package task pipelines). The
  two apps are heterogeneous (Flutter + Node) and already independent; a
  convention-only `apps/` layout achieves the goal with zero new tooling and
  no lock-in. This can be revisited if shared runtime code ever appears.
