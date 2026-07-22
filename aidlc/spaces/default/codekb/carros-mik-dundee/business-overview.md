# Business Overview — Carros Mik Dundee

> Reverse-engineered artifact. Adapted pass, 2026-07-22 (intent `260722-fix-ci-workflow-discover`), building on the full `260720-codebase-mapping` pass. Paths updated for the `apps/` restructuring; business domain unchanged.

## Business Domain

**Carros Mik Dundee** is a support-car dispatch and coordination platform for the **Gincana Mik Dundee** — a large scavenger-hunt (gincana) event held in Blumenau. The domain is **real-time field logistics**: teams competing in the event issue requests that need a support car and driver; a **Central Desk** (Mesa Central) coordinates the fleet; and **drivers / car teams** execute the missions on the ground, whose outcomes feed back into the event.

## System Shape (post-restructuring)

The system is one repository organized into four top-level areas:

| Area | Audience | Role |
|---|---|---|
| `apps/flutter_app/` (was `mobile/`) | Drivers / car teams | Field execution: missions, live GPS, comments, outcomes |
| `apps/web_app/` (was `web/`) | Central Desk + Leaders | Dispatch, monitoring, assignment, administration |
| `packages/contracts/` | Both apps (shared) | Documented Supabase surface (tables, RPCs, edge functions) shared by both clients — the cross-app contract reference |
| `supabase/` | Shared backend | Postgres, Auth, Realtime, Edge Functions — the single source of truth |

Both front-ends own no server of their own; all persistence, authorization, and cross-entity business rules live in Supabase, shared between them. There is no shared *code* between the two apps — they are coupled only through the Supabase schema contract (now documented in `packages/contracts/supabase-surface.md`).

## Purpose of Each App

- **`apps/flutter_app/` (driver app)** — Gives each driver a focused, real-time view of the missions assigned to *their* car, plus the tools to act on them (advance status, record outcome, comment, share to WhatsApp), and streams the car's GPS so the Central Desk always knows where every car is.
- **`apps/web_app/` (operator console)** — A single live operations console for coordinators: turn field needs into tracked requests, match the right car to each request, keep a live map of the fleet, and handle event administration (users, leaders, cars). Two operator personas: **Mesa Central** (full picture + provisioning) and **Líderes** (own a subset of teams).

## Primary Business Transactions

- **Driver sign-in and duty start** → authenticate, resolve role + car, register push token, begin location tracking.
- **Create and triage a request** (web) → operator creates a request, works it through a Kanban lifecycle via a governed status-transition RPC.
- **Assign / reassign a support car** (web) → server-side RPCs match a car to a request.
- **Work a mission** (mobile) → mission appears/updates in real time → driver advances status → posts comments / shares to WhatsApp.
- **Close a mission** (mobile) → `found` (atomic completion + car release + history, via the `set-mission-outcome` edge function) or `not_found` (direct table update).
- **Stay informed** (both) → push (FCM, mobile) + in-app realtime notifications, deep-linking into the relevant mission.

## Business Value

- **Coordination at scale** during a time-boxed live event where fleet position and mission state must stay current for hundreds of concurrent field actions.
- **Governed operations** — sensitive actions (status changes, assignment, user provisioning) route through RPCs and Edge Functions, keeping business rules and privilege server-side.
- **Shared live truth** — Supabase Realtime keeps every operator's and driver's view consistent without manual refresh.
- **Low-friction field reach** — WhatsApp integration meets participants where they already communicate.

## Scope Boundaries

- The driver app is field-execution-only; it consumes but never performs administrative operations (user/car management, assignment logic) — those live in `apps/web_app/` and the backend.
- Both apps are presentation + orchestration clients over Supabase; neither owns backend logic.
