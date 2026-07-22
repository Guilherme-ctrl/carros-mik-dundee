# Technology Stack — `web/`

> Reverse-engineered artifact. Scope: `web/` React+Vite package. First RE pass, 2026-07-20.

## Platform & Language

| Item | Value |
|---|---|
| Framework | React (SPA) |
| Language | TypeScript |
| Build tool | Vite |
| Package manager | npm |
| Deploy target | Vercel (SPA; `vercel.json` rewrites all routes to `/index.html`) |

## Runtime Dependencies

| Package | Version | Purpose |
|---|---|---|
| `react` | `^19.2.6` | UI framework |
| `react-dom` | `^19.2.6` | DOM renderer |
| `react-router-dom` | `^7.17.0` | Routing (guarded/nested routes) |
| `zustand` | `^5.0.14` | Client state (auth store only — `useAuth`) |
| `@supabase/supabase-js` | `^2.108.2` | Backend SDK: Postgres/PostgREST, Auth, Realtime, Edge Functions |
| `@tanstack/react-query` | `^5.101.0` | **Declared but unused** — no `useQuery`/`useMutation`/`QueryClient` anywhere; data fetching is hand-rolled `useState`/`useCallback` |
| `@react-google-maps/api` | `^2.20.8` | Google Maps rendering (dashboard live map, address autocomplete) |
| `@sentry/react` | `^10.58.0` | Error/perf monitoring (`tracesSampleRate: 1.0`) |
| `react-hot-toast` | `^2.6.0` | Toast notifications |
| `date-fns` | `^4.4.0` | Date formatting |
| `tailwindcss` | `^4.3.1` (+ `@tailwindcss/vite`) | Styling (CSS-first config, no `tailwind.config.js`) |

## Dev / Build Tooling

| Package | Version | Purpose |
|---|---|---|
| `vite` | `^8.0.12` | Dev server + bundler |
| `typescript` | `~6.0.2` | Type checking |
| `eslint` | `^10.3.0` | Linting |
| `typescript-eslint` | `^8.59.2` | TS lint rules |
| `eslint-plugin-react-hooks` | `^7.1.1` | Hooks lint rules |
| `eslint-plugin-react-refresh` | `^0.5.2` | Fast-refresh lint rules |
| `@types/node` | `^24` | Node type defs |
| `@vitejs/plugin-react` | (Oxc-based) | React Vite plugin |

> **Note:** several of these majors are notably ahead of typical
> current-release lines at the time of this scan (React 19.2, Vite 8,
> TypeScript 6, ESLint 10). Worth confirming with the team whether these
> are intentionally pinned to pre-release/experimental majors or a
> reproducibility concern — flagged, not assumed either way.

## Backend / External Services

| Service | Role |
|---|---|
| **Supabase** | Primary backend: Postgres (PostgREST), Auth, Realtime, Edge Functions. Shared with `mobile/`. |
| **Google Maps JS API** | Live ops map, address autocomplete |
| **Sentry** | Error/perf monitoring |
| **WhatsApp** (`wa.me` deep links) | Outbound field communication |
| **Vercel** | Hosting/deploy |

## Build-Time Configuration

Environment variables read via `import.meta.env`, defined in
`web/.env.local` (gitignored, untracked) and documented in
`web/.env.example`:

- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY`
- `VITE_SUPABASE_SERVICE_ROLE_KEY` — **see `code-quality-assessment.md`, Finding B**
- `VITE_GOOGLE_MAPS_API_KEY`
- `VITE_SENTRY_DSN`

## CI/CD

None in-repo — no `.github/workflows/`, no other CI config found. Deployment
is inferred to be Vercel's git-integration (`.vercel/project.json` present)
rather than an explicit pipeline. No pre-commit hooks (no husky/lint-staged).
