# Component Inventory — `web/`

> Reverse-engineered artifact. Scope: `web/` React+Vite package. First RE pass, 2026-07-20.

## Bootstrap / App Shell

| Component | Responsibility |
|---|---|
| `main.tsx` | Entrypoint: `Sentry.init`, mounts `<App />` in `StrictMode` |
| `App.tsx` | Route table, role-gated route wrappers (`AdminRoute`, `DashboardRoute`, `CentralRoute`), global `Toaster`, `NotificationsWatcher` |
| `lib/supabase.ts` | Single Supabase client singleton used by every feature |

## Feature: `auth`

| Component | Responsibility |
|---|---|
| `LoginPage` | Email/password sign-in form |
| `AuthProvider` | Wraps the app, wires `onAuthStateChange` |
| `useAuth` (zustand store) | Holds session + resolved role; source of truth for route guards |

## Feature: `admin`

| Component | Responsibility |
|---|---|
| `CreateUserPage` | Admin-only user provisioning form, calls `create-user` edge function |

## Feature: `users`

| Component | Responsibility |
|---|---|
| `UsersPage` | List/manage users |
| `useUsers.ts` | List, create, change-role, deactivate — all via edge functions |
| `CreateUserModal`, `EditRoleModal` | User CRUD modals |

## Feature: `leaders`

| Component | Responsibility |
|---|---|
| `LeadersPage` | Leader roster CRUD UI |
| `useLeaders.ts` | Table access for `leaders` |
| `LeaderFormModal` | Create/edit form |
| `StatusBadge` | Leader status indicator (duplicated pattern — see code-structure.md) |

## Feature: `cars`

| Component | Responsibility |
|---|---|
| `CarsPage` | Fleet CRUD + status management UI |
| `useCars.ts` | Table access for `cars`; `get_driver_users` RPC for driver lookup |
| `CarFormModal` | Create/edit form |
| `CarStatusBadge` | Car status indicator |

## Feature: `requests` (core domain, largest — 18 files)

| Component | Responsibility |
|---|---|
| `RequestsListPage` | List view with realtime updates |
| `KanbanPage` | Kanban board of requests by status |
| `NewRequestPage` | Create-request form |
| `RequestDetailSidebar` | Request detail panel (duplicated with `dashboard/RequestDetailSidebar` — see debt) |
| `RequestTimeline` | History timeline (`request_history`, `profiles` view) |
| `CommentsPanel` / `useComments.ts` | Comment thread, realtime |
| `useRequests.ts` | Core requests data access |
| `useUpdateStatus.ts` | `update_request_status` RPC wrapper |
| `RequestStatusBadge` | Status indicator |

## Feature: `assignment`

| Component | Responsibility |
|---|---|
| `useAssignCar.ts` | `assign_car_to_request` / `reassign_car` RPC wrappers |
| Assignment modal | UI for assign/reassign |

## Feature: `dashboard` (live ops — 14 files)

| Component | Responsibility |
|---|---|
| `DashboardPage` | Main live-ops screen: cars + requests realtime panels |
| `MapPanel`, `CarMarker`, `DestinationMarker` | Google Maps live map |
| `useCarLocations.ts` | `car_locations` table access |
| `RequestsPanel`, `CarsPanel` | Dashboard sub-panels |
| `RequestDetailSidebar` | Duplicate of `requests/RequestDetailSidebar` (see debt) |

## Feature: `notifications`

| Component | Responsibility |
|---|---|
| `useNotifications.ts` | Realtime watcher, powers `NotificationsWatcher` in `App.tsx` |
| `useUnreadMessageCounts.ts` | Per-user unread counts, `notifications` realtime filtered by `user_id` |
| mark-as-read service | Updates `read_at` |

## Shared

| Component | Responsibility |
|---|---|
| `shared/components/AppShell` | Layout shell + sidebar |
| `shared/components/ProtectedRoute` | Auth gate |
| `shared/components/RoleRoute` | Role-based route gate |
| `shared/components/ErrorBoundary` | Per-route error boundary |
| `shared/components/WhatsAppContactButton` | WhatsApp deep-link button |
| `shared/components/PhoneInput` | Phone number input |
| `shared/components/ui/{Button,Input,Card,AddressAutocompleteInput}` | UI primitives |
| `shared/utils/{whatsapp,phone,cn}.ts` | Formatting/class-name helpers |
| `shared/lib/formatRequestForWhatsApp.ts` | Request → WhatsApp text formatting |

## Cross-Component Notes

- Every feature's `use<Resource>.ts` hook is the single point of Supabase
  contact for that feature — no component reaches `supabase` directly.
- `NotificationsWatcher` is mounted once at `App.tsx` root, independent of
  route, so unread state stays live across navigation.
- Role-gating is duplicated as three near-identical wrapper components
  (`AdminRoute`, `DashboardRoute`, `CentralRoute`) inline in `App.tsx`
  rather than a single parametrized `RoleRoute` usage — minor
  consolidation opportunity.
