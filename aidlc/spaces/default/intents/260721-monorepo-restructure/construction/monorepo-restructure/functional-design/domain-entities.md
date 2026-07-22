# Domain Entities — `monorepo-restructure`

> This Bolt introduces **no new application domain entities**. The
> existing domain (`Mission`, `Comment`, `Request`, `Car`, `Leader`, `User`,
> etc. — see `codekb/mobile/architecture.md` and `codekb/web/architecture.md`)
> is unchanged; every entity below is a **repository-structure entity**
> scoped to this migration unit itself, not a business/application entity.
> This reframing is a deliberate interpretation — see this stage's
> `memory.md`.

## Repository-Structure Entities

### Application (2 instances)

| Attribute | `apps/flutter_app` | `apps/web_app` |
|---|---|---|
| Origin | `mobile/` (moved) | `web/` (moved) |
| Language/runtime | Dart / Flutter | TypeScript / React+Vite |
| Independent deps | `pubspec.yaml` | `package.json` |
| Independent build | `flutter build` | `npm run build` |
| Independent deploy | GitHub Actions → Play/TestFlight (manual dispatch) | Vercel git-integration (root dir needs manual update, C-4) |
| Owns | Its own `README.md`, its own tests, its own CI workflows |

**Relationship**: Siblings under `apps/`. Zero direct dependency between
them (R1). Both independently depend on the shared Supabase backend
(`supabase/`, unchanged, outside this migration's scope) and on
`packages/contracts/` as read-only reference documentation (not a build
dependency).

### ContractEntry (documentation entity, `packages/contracts/`)

| Attribute | Description |
|---|---|
| `name` | Table / RPC / Edge Function name, e.g. `update_request_status` |
| `kind` | `table` \| `rpc` \| `edge-function` |
| `purpose` | One-line description (Q1: summary depth) |
| `consumers` | Which app(s) call it — `flutter_app`, `web_app`, or both |
| `primary_files` | The file(s) per consuming app that actually make the call, e.g. `flutter_app: features/missions/data/datasources/missions_remote_datasource.dart` — **added at architecture review** to close a gap between the Q1 answer ("table only") and FR-3.1's acceptance criterion, which explicitly requires identifying "which files in each app call it — without opening either app's source." A bare app-name-level `consumers` column didn't satisfy that. `primary_files` stays a single-line file reference (not full signatures — Q1's "table only" spirit is preserved), sourced from the same `api-documentation.md` codekb files that already name the datasource/hook files per call. |

Sourced entirely from existing `codekb/mobile/api-documentation.md` and
`codekb/web/api-documentation.md` — no new discovery, pure synthesis
(cross-reference, not invention).

### ADR (documentation entity, `docs/adr/`, 2 instances per Q2)

| Attribute | ADR-1 | ADR-2 |
|---|---|---|
| Subject | Physical `apps/` layout (the move itself) | `packages/` as docs-only, no shared Dart/TS runtime code |
| Required sections | Context, Decision, Consequences, Alternatives Rejected (R10) |
| Alternatives it must name | ADR-1: keep `mobile/`+`web/` flat at root (the pre-move state); a full `apps/*` monorepo tool (Nx/Turborepo) instead of a plain directory convention | ADR-2: generated API clients now instead of hand-written docs; a shared TS-only contracts package (rejected — Dart can't consume it); no `packages/` at all |

### MigrationStep (process entity — see `business-logic-model.md`)

Not a persisted entity; listed here only because the 11-step migration
sequence is itself the unit's core "domain object" in the absence of an
application domain object. Each step has a precondition, an action, and a
verification (business-logic-model.md § Step Details) — the closest
analog to an entity lifecycle this unit has.

## What Was Deliberately NOT Modeled

- No new database tables, columns, or Supabase schema entities — this
  Bolt is client-repo-only; `supabase/` is untouched.
- No new UI component entities — `frontend-components.md` is skipped for
  this unit (see stage memory.md); the only "component" changes are
  `web/README.md`'s content replacement (FR-4.2), which is documentation,
  not a UI component.
