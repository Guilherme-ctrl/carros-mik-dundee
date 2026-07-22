# Business Overview — `mobile/` (Carros Mik Dundee Driver App)

> Reverse-engineered artifact. Scope: `mobile/` Flutter package. First RE pass, 2026-07-20.

## Business Domain

**Carros Mik Dundee** is a car-dispatch and coordination platform for the *Gincana Mik Dundee*, a large scavenger-hunt (gincana) event held in Blumenau. During the event, teams of "Leaders" (Líderes) issue requests that need a support car and driver to be fulfilled in the field. A **Central Desk** (Mesa Central) coordinates the fleet, and **drivers / car teams** execute the missions on the ground.

The `mobile/` package is the **driver-facing Flutter application**. It is the operational tool a driver uses in the field to receive assigned missions, track their car's GPS position, communicate mission progress, and report outcomes.

The three packages together form the system:

| Package | Audience | Role |
|---|---|---|
| `mobile/` (this repo) | Drivers / car teams | Field execution: missions, GPS, outcomes |
| `web/` | Central Desk + Leaders | Dispatch, monitoring, assignment |
| `supabase/` | Shared backend | Postgres, Auth, Realtime, Edge Functions |

## Purpose of the Mobile App

Give each driver a focused, real-time view of the missions assigned to *their* car, plus the tools to act on them, so the Central Desk always knows where every car is and how each request is progressing.

## Key Functionality (as implemented)

1. **Authentication & role gating** — Email/password sign-in via Supabase Auth. On login the app resolves the user's role from `user_roles`; a user without a configured role is refused access ("Acesso não configurado"). The signed-in driver is bound to a car via the `cars.driver_user_id` relationship.

2. **Mission (request) management** — The core domain. A driver sees the list of requests assigned to their car (`requests.assigned_car_id`), each joined with its Leader's name and phone. The driver can:
   - Advance a mission through **status transitions** (via `update_request_status` RPC).
   - Record an **outcome**: `found` (atomically completed, car released, history written by the `set-mission-outcome` edge function) or `not_found` (direct table update).
   - Read and post **comments** on a request (`request_comments`) for two-way field communication.
   - **Share a mission to WhatsApp** as pre-formatted text (leader contact, request details) via a deep-link.

3. **Live GPS tracking** — Periodic location upload while on duty. The app resolves the driver's car, then streams positions to the backend via the `upsert_car_location` RPC so the Central Desk can see the fleet move in real time.

4. **Notifications** — Push (Firebase Cloud Messaging) plus an in-app notification center backed by the `notifications` table, with an unread badge, realtime updates, mark-as-read, and deep-linking from a push tap into the relevant mission.

5. **Real-time responsiveness** — Supabase Realtime subscriptions keep the mission list, comment threads, and notification feed current without manual refresh.

## Primary Business Transactions

- **Driver sign-in and duty start** → authenticate, resolve role + car, register push token, begin location tracking.
- **Receive and work a mission** → mission appears/updates in real time → driver advances status → posts comments / shares to WhatsApp.
- **Close a mission** → report `found` (atomic completion + car release) or `not_found`.
- **Stay informed** → receive push/in-app notifications and deep-link into the relevant mission.

## Business Value

- **Coordination at scale** during a time-boxed live event where fleet position and mission state must stay current for hundreds of concurrent field actions.
- **Reduced radio/phone overhead** — status, comments, and WhatsApp share replace ad-hoc voice coordination.
- **Accountability** — every outcome and status change is recorded server-side (history), giving the Central Desk an auditable operational picture.

## Non-Goals (for the mobile app)

- Administrative user/car management, assignment logic, and role changes live in the backend / web dashboard. The mobile app **consumes** these (e.g. it never calls `create-user`, `deactivate-user`, `update-car-status`, `on-request-assigned`) and is intentionally scoped to field execution.
