# Code Structure — `web/`

> Reverse-engineered artifact. Scope: `web/` React+Vite package. First RE pass, 2026-07-20.

## Package Organization

Single-package SPA (no monorepo/workspaces), feature-sliced under `src/`:

```
web/
├── src/
│   ├── main.tsx                  # entrypoint: Sentry.init, React root render
│   ├── App.tsx                   # routes, role-gated route wrappers, Toaster
│   ├── index.css                 # Tailwind v4 CSS-first config
│   ├── lib/
│   │   └── supabase.ts           # Supabase client singleton
│   ├── features/
│   │   ├── auth/                 # Login, AuthProvider, useAuth (zustand)
│   │   ├── admin/                # CreateUserPage
│   │   ├── users/                # user list/create/role/deactivate (edge fns)
│   │   ├── leaders/               # leader CRUD
│   │   ├── cars/                 # car CRUD + status + driver lookup
│   │   ├── requests/              # core domain: lifecycle, Kanban, timeline, comments (18 files — largest)
│   │   ├── assignment/            # assign/reassign car (RPC-backed modal)
│   │   ├── dashboard/              # live ops map, cars/locations/requests panels (14 files)
│   │   └── notifications/          # realtime watcher, unread counts, mark-as-read
│   └── shared/
│       ├── components/            # AppShell, sidebar, ProtectedRoute, RoleRoute, ErrorBoundary, WhatsApp buttons, PhoneInput, ui/{Button,Input,Card,AddressAutocompleteInput}
│       ├── utils/                 # whatsapp.ts, phone.ts, cn.ts
│       └── lib/                   # formatRequestForWhatsApp.ts
├── package.json / package-lock.json
├── vite.config.ts
├── tsconfig.json / tsconfig.app.json / tsconfig.node.json
├── eslint.config.js
├── vercel.json
├── .env.example / .env.local (gitignored)
└── index.html
```

~5,368 LOC total across TS/TSX. Largest files: `NewRequestPage.tsx` (243),
`dashboard/DashboardPage.tsx` (242), `dashboard/RequestDetailSidebar.tsx`
(227), `requests/RequestsListPage.tsx` (222), `cars/CarsPage.tsx` (206).

## Per-Feature Convention

Each `features/<name>/` directory mixes page components, hooks
(`use<Thing>.ts`) that own Supabase access + realtime subscriptions for
that feature, and feature-scoped subcomponents. There is no strict
data/domain/presentation split like `mobile/`'s Clean Architecture — this
is a flatter, hook-centric React convention: a `use<Resource>.ts` hook
per feature owns fetch/mutate/subscribe, and page/panel components consume
it directly.

## Code Patterns & Conventions

- **Data access**: every Supabase call goes through the single
  `src/lib/supabase.ts` client; no per-feature client instances.
- **State management**: hand-rolled `useState` + `useCallback` per hook
  (no React Query despite it being installed — see debt).
- **Realtime**: `supabase.channel(name).on('postgres_changes', …)` inside
  a `useEffect`, one subscription per concern, cleaned up on unmount.
- **Auth/role gating**: `useAuth` (zustand) holds session + role;
  `ProtectedRoute` gates authentication, `RoleRoute`/inline `AdminRoute`/
  `DashboardRoute`/`CentralRoute` wrappers in `App.tsx` gate by role.
- **Privileged writes**: user-management mutations go through Edge
  Functions (`supabase.functions.invoke`) rather than direct table
  writes, keeping elevated privilege server-side.
- **Governed transitions**: request status changes and car
  assignment/reassignment go through RPCs, not raw `.update()`.
- **Styling**: Tailwind v4 utility classes, CSS-first config in
  `index.css` (no `tailwind.config.js`).

## File Classification

| Category | Examples |
|---|---|
| Bootstrap | `main.tsx`, `App.tsx`, `index.css` |
| Data access | `lib/supabase.ts`, per-feature `use<Resource>.ts` hooks |
| Domain/UI pages | `features/*/*Page.tsx` |
| Shared UI | `shared/components/`, `shared/components/ui/` |
| Shared logic | `shared/utils/`, `shared/lib/` |
| Config | `vite.config.ts`, `tsconfig*.json`, `eslint.config.js`, `vercel.json` |
| Env | `.env.example`, `.env.local` (gitignored) |
| Tests | **none present** |

## Notable Structural Observations

- **Duplicate stale copy at the workspace root** — see
  `code-quality-assessment.md` Finding A. `web/src` is authoritative.
- Two distinct `RequestDetailSidebar.tsx` components exist
  (`features/dashboard/` and `features/requests/`) with overlapping
  responsibility — candidate for consolidation.
- Status-badge components are duplicated per feature
  (`RequestStatusBadge`, `CarStatusBadge`, leader `StatusBadge`,
  `dashboard/RequestCard`'s inline badge) rather than a single shared
  component.
