# Architecture — `web/`

> Reverse-engineered artifact. Scope: `web/` React+Vite package. First RE pass, 2026-07-20.

## System Overview

`web/` is a **single-page React application** — the operator-facing
control plane (Central Desk + Leaders) for the Carros Mik Dundee dispatch
system. Like `mobile/`, it owns no server of its own: it is a real-time
presentation + orchestration client over the shared **Supabase** backend
(Postgres + Auth + Realtime + Edge Functions).

## Architectural Style

**Feature-sliced SPA, hook-centric data access.**

- **Feature-sliced** — code organized by business feature
  (`auth`, `admin`, `users`, `leaders`, `cars`, `requests`, `assignment`,
  `dashboard`, `notifications`) under `src/features/`, plus cross-cutting
  `src/shared/`.
- **Hook-centric data layer** — each feature owns one or more
  `use<Resource>.ts` hooks that wrap Supabase calls (select/insert/update/
  RPC/realtime) and expose them to page components; there is no separate
  domain/repository layer like `mobile/`'s Clean Architecture.
- **Server-owned business rules** — privileged writes (user management)
  route through Edge Functions; governed state transitions (status change,
  car assignment) route through RPCs — the browser never performs raw
  privileged writes.
- **Client state kept minimal** — only auth/session state lives in a
  client store (`zustand`); all domain data is fetched live from Supabase,
  refreshed by realtime subscriptions rather than cached client state.

## Module / Component Relationships

```mermaid
graph TD
    App[App.tsx<br/>routes + role guards] --> Auth[features/auth<br/>Login, AuthProvider, useAuth]
    App --> Admin[features/admin<br/>CreateUserPage]
    App --> Users[features/users]
    App --> Leaders[features/leaders]
    App --> Cars[features/cars]
    App --> Requests[features/requests<br/>Kanban, List, Detail, Comments]
    App --> Assignment[features/assignment]
    App --> Dashboard[features/dashboard<br/>live map + panels]
    App --> Notif[features/notifications<br/>NotificationsWatcher]

    Auth --> Supa[(Supabase<br/>Auth · Postgres · Realtime · Functions)]
    Users --> Supa
    Leaders --> Supa
    Cars --> Supa
    Requests --> Supa
    Assignment --> Supa
    Dashboard --> Supa
    Notif --> Supa

    Dashboard --> Maps[Google Maps JS]
    App --> Sentry[Sentry]

    subgraph Shared
      UI[shared/components/ui]
      WA[shared/utils/whatsapp]
    end
    Requests --> Shared
    Dashboard --> Shared
    Shared --> WAAPI[wa.me deep links]
```

Text fallback: `App.tsx` mounts every feature as a routed page, gated by
`ProtectedRoute` (authenticated) and role-wrapper components
(`AdminRoute`/`DashboardRoute`/`CentralRoute`, all reading role from
`useAuth`). Every feature reaches the same Supabase client singleton
directly through its own hooks — there is no intermediate service layer.
`dashboard` additionally integrates Google Maps; `App.tsx` initializes
Sentry at the root. `requests` and `dashboard` both use shared WhatsApp
helpers.

## Data Flow

1. **Inbound (reads):** Supabase Postgres tables → `.from().select()` in
   a feature's `use<Resource>.ts` hook → component state → render.
2. **Real-time:** Supabase Realtime channel → `postgres_changes` event →
   hook re-fetches or patches local state → component re-renders. No
   central store; each hook manages its own subscription lifecycle.
3. **Outbound (governed writes):** component → hook → `.rpc()` (status
   change, car assignment) or `.functions.invoke()` (user management) —
   never a raw privileged `.update()`/`.insert()` for these operations.
4. **Outbound (plain writes):** simpler CRUD (leaders, cars, comments)
   goes through direct `.insert()`/`.update()`/`.delete()` calls, relying
   on Postgres RLS for authorization.
5. **Auth:** `AuthProvider` + `useAuth` (zustand) hold session/role;
   `onAuthStateChange` keeps them in sync with Supabase Auth.

## Key Design Decisions

- **No client-side domain layer.** Unlike `mobile/`'s Clean Architecture,
  `web/` keeps data access directly in hooks — appropriate for a smaller,
  single-package SPA, but means business logic (e.g. status-transition
  validity) lives entirely server-side (RPCs), with the client only
  invoking it.
- **Privilege boundary enforced via Edge Functions.** All user-management
  mutations (`create-user`, `list-users`, `update-user-role`,
  `deactivate-user`) go through Edge Functions rather than direct table
  access — keeps elevated privilege off the client.
- **Realtime over caching.** No React Query adoption despite being
  installed; the team chose (or defaulted to) manual realtime-driven
  refetch instead of a cache/invalidation library.
- **One Supabase client singleton** (`lib/supabase.ts`) shared by every
  feature — no per-feature client instantiation.

## Interaction Diagrams

### 1. Central Desk Login → Role Resolution

```mermaid
sequenceDiagram
    participant U as Operator
    participant Login as LoginPage
    participant Auth as useAuth (zustand)
    participant Supa as Supabase Auth/Postgres

    U->>Login: enter email/password
    Login->>Supa: auth.signInWithPassword
    Supa-->>Login: session
    Login->>Auth: onAuthStateChange fires
    Auth->>Supa: user_roles.select('role').eq(user_id)
    Supa-->>Auth: role
    Auth-->>App: session + role available
    App->>App: ProtectedRoute / RoleRoute admit
```

### 2. Creating and Triaging a Request (Kanban lifecycle)

```mermaid
sequenceDiagram
    participant U as Operator
    participant New as NewRequestPage
    participant List as RequestsListPage / KanbanPage
    participant Hook as useRequests / useUpdateStatus
    participant Supa as Supabase

    U->>New: fill request form
    New->>Supa: requests.insert(...)
    Supa-->>New: created row

    Supa-->>List: Realtime requests-realtime (INSERT) → re-fetch
    List->>Supa: requests.select('*, leaders(name,phone)').order(created_at desc)

    U->>List: drag card to new status
    List->>Hook: updateStatus(requestId, newStatus, notes)
    Hook->>Supa: rpc update_request_status(p_request_id, p_new_status, p_notes)
    Supa-->>Hook: ok
    Supa-->>List: Realtime requests-realtime (UPDATE) → re-fetch
```

### 3. Assigning a Support Car to a Request

```mermaid
sequenceDiagram
    participant U as Operator
    participant Sidebar as RequestDetailSidebar
    participant Modal as Assignment modal
    participant Hook as useAssignCar
    participant Supa as Supabase

    U->>Sidebar: open request detail
    Sidebar->>Supa: cars/get_driver_users (eligible drivers)
    U->>Modal: pick car / driver
    Modal->>Hook: assignCar(requestId, carId)
    Hook->>Supa: rpc assign_car_to_request(p_request_id, p_car_id)
    Supa-->>Hook: ok

    alt reassignment needed
        U->>Modal: pick different car
        Modal->>Hook: reassignCar(requestId, newCarId)
        Hook->>Supa: rpc reassign_car(p_request_id, p_new_car_id)
    end

    Supa-->>Sidebar: Realtime request_history (INSERT) → timeline updates
```

### 4. Live Operations Dashboard (map + panels)

```mermaid
sequenceDiagram
    participant Dash as DashboardPage
    participant MapP as MapPanel
    participant Supa as Supabase

    Dash->>Supa: requests.select (open work)
    Dash->>Supa: cars.select (fleet)
    MapP->>Supa: car_locations.select

    Supa-->>Dash: Realtime dashboard-requests (requests) → refresh panel
    Supa-->>Dash: Realtime dashboard-cars (cars) → refresh panel
    Supa-->>MapP: Realtime dashboard-locations (car_locations) → move markers
```

### 5. User Provisioning (privileged, edge-function-gated)

```mermaid
sequenceDiagram
    participant Admin as Central Admin
    participant Page as CreateUserPage
    participant Hook as useUsers
    participant Fn as create-user (Edge Fn)
    participant Supa as Supabase Auth/Postgres

    Admin->>Page: fill new-user form
    Page->>Hook: createUser(email, role, ...)
    Hook->>Fn: functions.invoke('create-user', {...})
    Fn->>Supa: (server-side, service-role) create auth user + user_roles row
    Fn-->>Hook: result
    Hook-->>Page: success/error toast
```

## Improvement Opportunities

- Resolve the duplicate stale app copy at the workspace root (see
  `code-quality-assessment.md` Finding A) before it causes a "which
  version am I editing" mistake.
- Either adopt `@tanstack/react-query` or remove it — currently pure
  dead weight.
- Consolidate the two `RequestDetailSidebar.tsx` components and the
  per-feature status-badge duplication into `shared/`.
- Add a test layer — currently zero coverage on real-time dispatch logic.
- Add a CI pipeline (lint + type-check + build at minimum) before merge.
