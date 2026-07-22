# Dependencies — `web/`

> Reverse-engineered artifact. Scope: `web/` React+Vite package. First RE pass, 2026-07-20.

## External Dependencies (runtime)

See `technology-stack.md` for the full versioned table. Summary by role:

- **Backend client**: `@supabase/supabase-js` — sole data-access layer.
- **Routing**: `react-router-dom`.
- **State**: `zustand` (auth only); **`@tanstack/react-query` installed but
  entirely unused** — dead-weight dependency or a not-yet-adopted
  refactor target (see `code-quality-assessment.md` Finding 3).
- **Maps**: `@react-google-maps/api`.
- **Observability**: `@sentry/react`.
- **UX**: `react-hot-toast`, `date-fns`, `tailwindcss`.

## External Services

| Service | Coupling |
|---|---|
| Supabase (Postgres, Auth, Realtime, Edge Functions) | Hard dependency — the only backend, shared with `mobile/` |
| Google Maps JS API | Live map + address autocomplete; key currently unrestricted-by-referrer (see debt) |
| Sentry | Error/perf monitoring |
| WhatsApp (`wa.me`) | Outbound only |
| Vercel | Hosting/deploy |

## Internal Cross-Package Dependencies

`web/` shares **zero code** with `mobile/` — no shared package or library
between them (see `mobile/dependencies.md` for the full shared-surface
table). They are coupled only through the Supabase schema:

| Shared surface | web/ | mobile/ |
|---|---|---|
| Tables | `requests`, `cars`, `car_locations`, `leaders`, `user_roles`, `request_history`, `request_comments`, `notifications`, `profiles` (view) | `user_roles`, `push_tokens`, `cars`, `requests`, `request_comments`, `notifications` |
| RPCs | `assign_car_to_request`, `reassign_car`, `update_request_status`, `get_driver_users` | `update_request_status`, `upsert_car_location`, `debug_auth_uid` |
| Edge functions | `create-user`, `list-users`, `update-user-role`, `deactivate-user` | `set-mission-outcome` |
| Realtime tables | `requests`, `cars`, `car_locations`, `request_comments`, `notifications` | `requests`, `request_comments`, `notifications` |

`requests`, `request_comments`, `notifications`, and `update_request_status`
are the primary overlap — both clients drive and observe the same
request/mission lifecycle in real time. No compile-time contract check
exists between `web/`, `mobile/`, and the Supabase schema.

## Dependency Risk Notes

- Several majors are notably ahead of typical current releases (React
  19.2, Vite 8, TypeScript 6, ESLint 10) — worth confirming pinning intent
  with the team (see `technology-stack.md`).
- No dependency-update automation observed (no Renovate/Dependabot config
  found in `web/`).
- `@tanstack/react-query` is a candidate for removal (unused) or adoption
  (would remove significant hand-rolled fetch/refetch boilerplate).
