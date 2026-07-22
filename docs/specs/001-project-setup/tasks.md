# Tasks — 001 Project Setup

- [ ] **T01.1** Criar estrutura de pastas do monorepo (`mobile/`, `web/`, `supabase/`, `docs/`)
- [ ] **T01.2** `flutter create mobile --project-name carros_mik_dundee` e validar que abre em emulador
- [ ] **T01.3** Adicionar todas as dependências ao `mobile/pubspec.yaml` conforme steering/tech.md e rodar `flutter pub get`
- [ ] **T01.4** Criar `mobile/lib/core/config/app_config.dart` com constantes de `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `GOOGLE_MAPS_API_KEY` via `String.fromEnvironment`
- [ ] **T01.5** Inicializar Supabase em `mobile/lib/main.dart` com `await Supabase.initialize(url:, anonKey:)`
- [ ] **T01.6** `npm create vite@latest web -- --template react-ts` e validar que abre no browser
- [ ] **T01.7** Instalar dependências web (`@supabase/supabase-js`, `@tanstack/react-query`, `react-router-dom`, `tailwindcss`, `date-fns`, `react-hot-toast`, `zustand`)
- [ ] **T01.8** Configurar Tailwind CSS no web (`tailwind.config.ts`, `postcss.config.js`, import no `index.css`)
- [ ] **T01.9** Criar `web/src/lib/supabase.ts` com `createClient(import.meta.env.VITE_SUPABASE_URL, import.meta.env.VITE_SUPABASE_ANON_KEY)`
- [ ] **T01.10** Criar `web/.env.example` com `VITE_SUPABASE_URL=` e `VITE_SUPABASE_ANON_KEY=`
- [ ] **T01.11** Criar `mobile/dart-define.example` com `SUPABASE_URL=`, `SUPABASE_ANON_KEY=`, `GOOGLE_MAPS_API_KEY=`
- [ ] **T01.12** `supabase init` na pasta `supabase/` e configurar `config.toml`
- [ ] **T01.13** Criar `supabase/migrations/001_create_users_roles.sql` (tabela + RLS + `get_user_role()`)
- [ ] **T01.14** Criar `supabase/seed.sql` vazio (placeholder para dados de teste)
- [ ] **T01.15** Criar `.gitignore` raiz cobrindo `.env`, `*.dart-define`, chaves e pastas de build
- [ ] **T01.16** Testar health check no Flutter: `supabase.from('user_roles').select().limit(1)` sem crash
- [ ] **T01.17** Testar health check no React: idem via `useEffect` na `App.tsx` e logar no console
- [ ] **T01.18** Criar `README.md` raiz com instruções de setup local (como rodar cada plataforma)
