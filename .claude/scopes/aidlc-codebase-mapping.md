---
name: codebase-mapping
depth: Minimal
keywords: []
description: Map and document an existing codebase, no code changes
---

# codebase-mapping scope

Minimal depth aimed at understanding an existing system, not changing it.
Only the bootstrap stages, reverse-engineering, and practices-discovery
run: scaffold the record, detect and classify the workspace, initialize
state, reverse-engineer the codebase into architecture, component, API,
and interaction documentation, then capture the team's baseline practices
into the memory layers. Nothing is built, designed, or deployed.

## Why these stages, why skip those

Codebase-mapping answers two questions — "how does this system work?" and
"how does this team already work?" — so it keeps the stages that produce a
map and a practices baseline: workspace-scaffold, workspace-detection,
state-init, reverse-engineering, practices-discovery. Everything else is
SKIP because there is no change to specify or ship.

The distinctive skip is `requirements-analysis`, which every stock
brownfield scope (`bugfix`, `refactor`, `poc`, `security-patch`) executes
alongside reverse-engineering. Those scopes gather requirements because
they go on to change code; codebase-mapping produces documentation only,
so there is no requirement to analyze — the reverse-engineering artifacts
are the deliverable. `code-generation` and `build-and-test` are likewise
SKIP: this scope writes no application code. The whole ideation phase, all
design and NFR ceremony, and the entire operation phase are skipped for the
same reason — there is nothing to build or run.

If the mapping surfaces work to do, re-scope to `bugfix`/`refactor`/
`feature` and run the appropriate arc on the real change.

## Membership

Keyword triggers: none (`keywords: []`) — this scope is never inferred
automatically. Reach it explicitly via `/aidlc --scope codebase-mapping`
or the compose flow. Initialization plus reverse-engineering and
practices-discovery execute; everything else is SKIP.
