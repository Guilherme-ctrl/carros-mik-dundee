# ADR 0002 — `packages/` holds documentation-only shared contracts

- Status: Accepted
- Date: 2026-07-21

## Context

`apps/flutter_app/` and `apps/web_app/` (see ADR 0001) are independent
applications, but they are not unrelated: both call the **same Supabase
backend** — the same Postgres tables, the same RPCs, and the same Edge
Functions. Today nothing is physically shared between them; each app
independently assumes the shape of that backend surface, and there is **no
compile-time contract check** linking either app to the Supabase schema. A
migration or RPC signature change surfaces only at runtime.

The restructuring introduced a top-level `packages/` directory as the
conventional home for shared, framework-agnostic material. The question this
ADR settles is **what is allowed to live there** in the current pass.

The two apps are written in different languages (Dart and TypeScript) running
on different runtimes (Flutter and the browser/Node). There is no single
artifact that both could import directly without a code-generation pipeline
translating a source-of-truth (e.g. the Postgres schema) into per-language
clients.

## Decision

`packages/` — starting with `packages/contracts/` — holds
**documentation only**. It contains a hand-written, human-readable reference
of the shared Supabase surface (`supabase-surface.md`): each table, RPC, and
Edge Function, what it does, which app(s) consume it, and a representative
calling file per app.

`packages/` MUST NOT contain executable code, generated clients, generated
types, or anything importable by either app. Nothing under `packages/` is a
build dependency of `apps/flutter_app/` or `apps/web_app/`; deleting it must
not affect either app's build. The authoritative, executable schema remains
in `supabase/`; the docs under `packages/contracts/` are a derived,
best-effort mirror that defers to `supabase/` on any disagreement.

Generated-client / shared-type tooling is **explicitly deferred** — not
adopted and not scaffolded in this pass.

## Consequences

- A developer can open `packages/contracts/supabase-surface.md` and see, for
  any table/RPC/Edge Function, which files in each app touch it — without
  reading either app's source. This gives a shared mental model and a review
  aid for backend changes.
- The two apps stay fully independent: no new cross-directory build
  dependency is introduced, preserving the independence established in
  ADR 0001.
- The shared document is maintained by hand and can drift from `supabase/`.
  This is an accepted trade-off for this pass; `supabase/` remains
  authoritative and the mitigation is the documented "if this disagrees with
  `supabase/`, `supabase/` wins" rule.
- If compile-time contract safety later becomes worth its cost, a
  code-generation step can be added under `packages/` without moving
  anything — the directory is already the agreed home for shared material.

## Alternatives Rejected

- **Put shared Dart/TypeScript runtime code in `packages/`.** Rejected: the
  two apps target different languages and runtimes, so there is no runtime
  artifact both can consume; introducing one would create the cross-app
  coupling ADR 0001 deliberately avoids.
- **Generate typed clients now** (e.g. from the Postgres schema or an
  OpenAPI/PostgREST spec) into `packages/`. Rejected as premature for this
  structural pass: it adds a build pipeline, generation tooling, and CI
  wiring that are out of scope for a directory-restructuring change. Deferred,
  not dismissed.
- **Omit `packages/` entirely and document the backend surface inside each
  app.** Rejected: it duplicates the same knowledge in two places and gives
  no single, neutral place to reason about the contract both apps share.
