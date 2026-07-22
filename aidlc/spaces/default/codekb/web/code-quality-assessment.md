# Code Quality Assessment — `web/`

> Reverse-engineered artifact. Scope: `web/` React+Vite package. First RE pass, 2026-07-20.

## 🔴 CRITICAL — Duplicate stale app copy at the workspace root

The workspace root (`/Users/soares/dev/carros-mik-dundee/`, **outside**
`web/`) contains a full **second copy** of this application: an identical
`package.json`, `vite.config.ts`, `tsconfig*.json`, `index.html`, and a
`src/` tree.

A file-level diff (`diff -rq src web/src`) shows the root copy is an
**older snapshot** — it is missing:
- `notifications/notificationsService.ts`
- `notifications/useUnreadMessageCounts.ts`
- `shared/components/PhoneInput.tsx`
- `shared/components/WhatsAppContactButton.tsx`
- the entire `shared/utils/` directory

...plus roughly 13 further files that differ. **`web/src` is the
authoritative, current version.** Both copies are untracked (no commits
exist yet in this workspace).

**Impact:** anyone who opens the root-level files instead of `web/`'s will
silently edit a stale, divergent copy — a significant footgun, especially
before the first commit locks in which tree is "real."

**Remediation:** confirm with the team, then delete or clearly archive
the root-level duplicate (`src/`, `package.json`, `index.html`,
`vite.config.ts`, `tsconfig*.json`, `public/`) so only `web/` remains.

## 🟠 HIGH (latent security) — service_role secret in client env

`web/.env.local` defines `VITE_SUPABASE_SERVICE_ROLE_KEY=<real service_role JWT>`,
and the variable name is echoed in `web/.env.example`. Also present in the
same file: a live Google Maps API key and a live Sentry DSN.

Verified independently:
- `git check-ignore -v web/.env.local` → matched by `web/.gitignore:13:
  *.local` — **the file IS gitignored and not tracked** (`git ls-files`
  confirms it is absent from the index). It is not committed today.
- `grep -rn "SERVICE_ROLE\|service_role" web/src` → **zero references** —
  the key is not currently read anywhere in the client bundle.

**Why it's still a real risk:** the `VITE_` prefix is a Vite convention
that means "safe to expose to the browser." A service_role key is the
**opposite** of that — it bypasses Row Level Security entirely. Today
nobody references it, but the moment any future code writes
`import.meta.env.VITE_SUPABASE_SERVICE_ROLE_KEY`, that full-privilege key
ships to every browser that loads the app. This is a footgun sitting
loaded, not an active leak.

**Remediation:**
1. Remove `VITE_SUPABASE_SERVICE_ROLE_KEY` from `web/.env.local` and
   `web/.env.example` entirely — a service_role key has no legitimate use
   in this client at all; privileged operations already correctly route
   through Edge Functions (server-side), which have their own env.
2. If this key has ever been used for any manual/local privileged
   operation, rotate it in the Supabase dashboard regardless, since it's
   been sitting in a plaintext local file.
3. Restrict the Google Maps API key by HTTP referrer in the Google Cloud
   Console — it is a client-exposed key by design, but should be scoped.

## Test Coverage — Zero

- No test directories (`__tests__`, `*.test.*`, `*.spec.*`, `e2e/`,
  `cypress/`) anywhere in `web/`.
- No test framework installed (no vitest/jest/testing-library/playwright
  in `package.json`).
- No `test` npm script, no coverage configuration.
- **Assessment:** 0% coverage on a system driving real-time dispatch
  during a live event. Directly violates the org testing posture (80%
  line-coverage floor for `feature`/`mvp` scope) — see
  `aidlc/spaces/default/memory/org.md` § Testing Posture.

## Linting

- ESLint 9 flat config (`eslint.config.js`): `js.recommended` +
  `typescript-eslint.recommended` (the **non-type-checked** variant — the
  stricter `recommendedTypeChecked`/`strictTypeChecked` presets are not
  adopted) + `react-hooks` + `react-refresh`.
- Runnable via `npm run lint`, but **not wired to CI** (there is no CI).
- `tsconfig.app.json` does not explicitly set `"strict": true` — relies
  on TypeScript defaults rather than an intentional strict baseline.

## CI/CD

**None in-repo.** No `.github/workflows/`, no other CI configuration.
Deployment is inferred to be Vercel's git-integration
(`.vercel/project.json` present) rather than an explicit, inspectable
pipeline. No pre-commit hooks (no husky/lint-staged). **Nothing enforces
lint, type-check, or a successful build before a change reaches
production.**

## Documentation

`README.md` is the **unmodified Vite starter template**
("React + TypeScript + Vite") — no project-specific setup, architecture,
or onboarding documentation. Effectively no inline doc comments either
(only 1 `console.*` call in the whole tree, which at least indicates
disciplined logging hygiene).

## Type Hygiene

Genuinely clean by static signals: **0** occurrences of `any`/`as any`,
**0** `@ts-ignore`, **0** `eslint-disable`, **0** `TODO`/`FIXME`/`HACK`
comments anywhere in `web/src`. Combined with consistent feature-slice
organization and typed interfaces throughout, the code itself is tidy —
the gaps here are process (tests, CI, docs), not code cleanliness.

## Technical Debt Signals (ranked)

| # | Signal | Severity | Location |
|---|---|---|---|
| 1 | Duplicate stale app copy at workspace root | Critical | workspace root |
| 2 | `service_role` key present in client-side `.env.local` (not currently referenced, but a live footgun) | High | `web/.env.local` |
| 3 | `@tanstack/react-query` installed, entirely unused | Medium | `package.json` |
| 4 | Zero tests, no CI gate | Medium | whole package |
| 5 | Starter-template README, no project docs | Low | `README.md` |
| 6 | Duplicated component logic (two `RequestDetailSidebar.tsx`; status-badge components repeated per feature) | Low | `features/dashboard/`, `features/requests/`, `features/cars/`, `features/leaders/` |
| 7 | ESLint not type-aware; no explicit `"strict": true` | Low | `eslint.config.js`, `tsconfig.app.json` |
| 8 | Sentry `tracesSampleRate: 1.0` (100% sampling) | Low | `main.tsx` |

## Summary Verdict

Clean, consistent, well-typed code with a sensible feature-sliced
structure — but the package currently has **zero automated tests**, **no
CI gate of any kind**, and two structural hazards that should be resolved
promptly: the **duplicate stale copy at the workspace root** (a daily
confusion risk) and the **service_role key sitting in client env**
(a loaded-but-unfired security footgun).
