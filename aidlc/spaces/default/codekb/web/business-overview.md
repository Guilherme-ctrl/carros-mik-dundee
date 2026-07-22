# Business Overview — `web/` (Central Desk + Leaders Dashboard)

## Business Domain

**Carros Mik Dundee** is a support-car dispatch and coordination system built
for the **Gincana Mik Dundee** — a scavenger-hunt / gymkhana event. The domain
is **real-time field logistics**: teams competing in the event request support
cars, a central coordination desk assigns cars to those requests, and the cars
carry out missions (drive teams, deliver items, resolve situations) whose
outcomes feed back into the event.

The `web/` package is the **operator-facing control plane** of this system. It
is the React + Vite single-page dashboard used by two operator personas:

- **Mesa Central (Central Desk)** — the coordination authority. Sees the full
  live picture, provisions users, manages the car fleet and team leaders,
  triages incoming requests, and drives every request through its lifecycle.
- **Líderes (Leaders / team-leaders)** — coordinators responsible for a subset
  of teams. Create and track requests, communicate with the desk, and follow
  car assignments relevant to them.

The **drivers and on-the-ground car teams** are served by the separate `mobile/`
(Flutter) app, not by `web/`. Both front-ends share one **Supabase** backend
(Postgres + Auth + Realtime + Edge Functions), which is the system's single
source of truth.

## Purpose

`web/` exists to give event coordinators a **single live operations console**
for the duration of the event. Its purpose is to:

1. Turn field needs into tracked **requests** and drive them to resolution.
2. Match the right **support car** to each request quickly (assign / reassign).
3. Give the Central Desk **situational awareness** — a live map of cars and a
   real-time board of open work.
4. Keep every actor **in sync in real time** (Supabase Realtime pushes request,
   comment, car, location, and notification changes to the browser without
   polling).
5. Handle the operational **administration** the event needs: creating and
   deactivating user accounts, assigning roles, and maintaining the roster of
   team leaders and cars.

Because it is built for a short-lived, high-tempo live event, the emphasis is on
**immediacy and coordination**, not long-horizon data management.

## Key Functionality

### Authentication & Role-Based Access
- Email/password sign-in via Supabase Auth.
- Session and role resolution (role read from `user_roles`); a Zustand store
  (`useAuth`) holds the session and resolved role.
- Route protection: `ProtectedRoute` gates authenticated areas; `RoleRoute`
  restricts pages to specific roles (e.g. admin-only user provisioning).

### Request Lifecycle Management (core domain)
- Create requests, list them, and view a **Kanban board** of requests by status.
- Per-request **timeline/history** (`request_history`) and **comments/chat**
  (`request_comments`).
- Drive **status transitions** through a governed RPC (`update_request_status`)
  rather than raw table writes, so transitions are validated and logged
  server-side.
- Cancel requests.

### Car Assignment
- Assign a support car to a request and reassign it to another car, via
  server-side RPCs (`assign_car_to_request`, `reassign_car`) invoked from a
  modal. Driver-user lookup (`get_driver_users`) surfaces eligible drivers.

### Live Operations Dashboard
- A live map (Google Maps) plotting cars (`car_locations`) and request
  destinations, with request cards and a detail sidebar. Updates stream in via
  Realtime subscriptions on `cars` and `car_locations`.

### Fleet & Roster Administration
- **Cars**: CRUD plus status management and driver-user association.
- **Leaders**: CRUD for team-leaders.
- **Users**: list / create / change role / deactivate, performed through
  privileged **Edge Functions** (`create-user`, `list-users`,
  `update-user-role`, `deactivate-user`) rather than direct table access.

### Notifications
- A realtime notification watcher, per-user unread message counts, and a
  mark-as-read service, backed by the `notifications` table (subscriptions
  filtered by `user_id`).

### Field Communication
- WhatsApp deep links (`wa.me`) and a helper that formats a request into a
  WhatsApp-ready message, letting operators reach drivers/leaders through the
  channel they already use in the field.

## Business Value

- **Faster dispatch** — requests and cars are matched from one screen with
  server-validated transitions, reducing coordination errors during a fast event.
- **Shared live truth** — Realtime keeps every operator's view consistent
  without manual refresh, critical when multiple coordinators act at once.
- **Governed operations** — sensitive actions (status changes, assignment, user
  provisioning) go through RPCs and Edge Functions, keeping business rules and
  privilege on the server rather than in the browser.
- **Low-friction field reach** — WhatsApp integration meets participants where
  they already communicate.

## Scope Boundaries

- `web/` is **operator-facing only**; drivers/car-teams use `mobile/`.
- `web/` owns **no backend logic of its own** — all persistence, authorization,
  and business rules live in Supabase (shared with `mobile/`). `web/` is a
  presentation + orchestration client over that backend.
- Six of the backend's ten Edge Functions (`on-outcome-set`,
  `on-request-assigned`, `on-status-updated`, `set-mission-outcome`,
  `update-car-status`) are webhook- or mobile-facing and are **not** invoked by
  `web/`.
