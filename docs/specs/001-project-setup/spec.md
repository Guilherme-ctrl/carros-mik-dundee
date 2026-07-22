# 001 — Project Setup

## Contexto

Nenhum código existe ainda. É necessário criar a estrutura base do monorepo com os três componentes (mobile Flutter, web React, backend Supabase) antes de qualquer feature.

## Objetivo

Criar o esqueleto funcional do projeto com CI mínimo, variáveis de ambiente configuradas e comunicação básica com Supabase validada.

## Problema

Sem estrutura base, nenhuma story subsequente pode ser desenvolvida em paralelo ou integrada.

## Escopo

- Criar monorepo com pastas `mobile/`, `web/`, `supabase/`
- Configurar projeto Flutter com dependências do `pubspec.yaml`
- Configurar projeto React com Vite + TypeScript + Tailwind
- Criar projeto no Supabase (ou usar local via `supabase start`)
- Criar migration inicial com `user_roles` e helper `get_user_role()`
- Configurar variáveis de ambiente em ambas as plataformas
- Verificar conexão básica Supabase em ambos (health check)

## Fora do escopo

- Implementação de qualquer feature
- Autenticação real
- UI de telas

## Regras de negócio

- `SUPABASE_URL` e `SUPABASE_ANON_KEY` nunca devem ser hardcoded
- Flutter: variáveis via `--dart-define`
- React: variáveis via arquivo `.env` com prefixo `VITE_`
- `.env` e `*.dart-define` no `.gitignore`

## Critérios de aceite

- [ ] `flutter pub get` executa sem erro
- [ ] `npm install` no web executa sem erro
- [ ] App Flutter abre em emulador/device sem crash
- [ ] App React abre no browser sem erro de console
- [ ] Chamada `supabase.from('user_roles').select()` retorna (mesmo que lista vazia)
- [ ] Migration `001_create_users_roles.sql` aplicada no banco
- [ ] `get_user_role()` function existe no banco
- [ ] `.env.example` e `dart-define.example` documentam as variáveis necessárias

## Checklist técnico

- [ ] Criar `carros-mik-dundee/` com `mobile/`, `web/`, `supabase/`, `docs/`
- [ ] `flutter create mobile` com nome `carros_mik_dundee`
- [ ] Adicionar dependências ao `pubspec.yaml` (ver steering/tech.md)
- [ ] `npm create vite@latest web -- --template react-ts`
- [ ] Instalar deps React: `@supabase/supabase-js`, `tailwindcss`, `react-router-dom`, `@tanstack/react-query`, `date-fns`, `react-hot-toast`
- [ ] Configurar Tailwind no web
- [ ] `supabase init` na pasta `supabase/`
- [ ] Criar `supabase/migrations/001_create_users_roles.sql`
- [ ] Criar `.env.example` no web
- [ ] Criar `dart-define.example` no mobile
- [ ] Adicionar `.env` e arquivos de segredo ao `.gitignore` raiz
- [ ] Verificar health check em ambos os clientes

## Riscos

- Versão do Flutter SDK pode conflitar com alguma dependência → checar `flutter --version` antes
- `supabase_flutter` pode requerer configuração Android/iOS específica (AndroidManifest, Info.plist)
- Google Maps SDK requer setup de billing no Google Cloud

## Observações para code review

- `pubspec.yaml` deve ter todas as dependências listadas em steering/tech.md
- Nenhuma chave de API deve estar commitada
- Estrutura de pastas deve seguir exatamente steering/structure.md
