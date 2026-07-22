# Steering — Tecnologia

## Stack obrigatória

| Camada | Tecnologia | Responsabilidade |
|--------|-----------|-----------------|
| Mobile | Flutter (Dart SDK ^3.9) | App dos motoristas e equipes de carro |
| Web | React + TypeScript | Dashboard da Mesa Central e Líderes de Mesa |
| Backend | Supabase | Auth, banco, realtime, storage, edge functions |

Não substituir nenhuma dessas tecnologias. Não propor Firebase como backend.

---

## Flutter — Mobile

### Bibliotecas obrigatórias

| Lib | Uso |
|-----|-----|
| `flutter_bloc` ^8 | State management — Cubits por feature |
| `flutter_modular` ^6 | DI e roteamento modular |
| `supabase_flutter` | Client Supabase (auth + realtime + DB) |
| `geolocator` | GPS em background |
| `flutter_local_notifications` | Notificações locais ao receber missão |
| `url_launcher` | Abrir link do Maps e WhatsApp |
| `dartz` | `Either<Failure, T>` — tratamento funcional de erros |
| `equatable` | Value equality em entidades e states |
| `flutter_secure_storage` | Armazenar session token Supabase |
| `shared_preferences` | Cache leve de dados do usuário |
| `intl` | Datas em pt_BR |
| `flutter_svg` | Assets SVG |
| `google_maps_flutter` | Mapa no mobile (visualização da missão) |

### Arquitetura Flutter

Clean Architecture por feature: `domain → data → presentation`.

```
features/<feature>/
  domain/
    entities/
    repositories/      # interfaces abstratas
    usecases/
  data/
    datasources/       # SupabaseRemoteDatasource
    models/            # extends entidade, fromJson
    repositories/      # implementações
  presentation/
    cubit/             # Cubit + State (Equatable)
    pages/
    widgets/
  <feature>_module.dart
```

Estado de GPS transmitido via `BackgroundService` — serviço isolado que publica coordenadas para o Supabase a cada 10 segundos.

---

## React — Web

### Bibliotecas recomendadas

| Lib | Uso |
|-----|-----|
| Vite | Build tool |
| TypeScript | Tipagem |
| React Router v6 | Roteamento |
| TanStack Query (React Query) | Cache e sincronização de dados |
| `@supabase/supabase-js` | Client Supabase |
| Tailwind CSS | Estilização utilitária |
| shadcn/ui ou Radix UI | Componentes acessíveis |
| `react-leaflet` ou `@react-google-maps/api` | Mapa central |
| Zustand | Estado global leve (sessão, filtros) |
| `react-hot-toast` | Feedback visual de ações |
| `date-fns` (com `pt-BR` locale) | Formatação de datas |

### Arquitetura React

```
src/
  features/
    auth/
    dashboard/
    leaders/
    cars/
    requests/
    assignment/
    map/
  shared/
    components/
    hooks/
    lib/
    types/
  App.tsx
  main.tsx
```

Realtime via `supabase.channel()` — subscriptions em hooks dedicados por feature.

---

## Supabase

### Auth

- Provedores: Email/Password (sem magic link no MVP — senhas simples para operação em evento)
- JWT com RLS no PostgreSQL
- Roles via `user_roles` + `app_metadata`

### PostgreSQL

- RLS ativado em todas as tabelas públicas
- Timezone do banco: `UTC` — frontend converte para GMT-3 (`America/Sao_Paulo`)
- Todas as tabelas com `created_at TIMESTAMPTZ DEFAULT now()` e `updated_at`

### Realtime

- Subscriptions Postgres Changes em: `requests`, `request_history`, `car_locations`, `notifications`
- Presença de motoristas via `Realtime Presence` (canal `drivers`)

### Storage

- Bucket `attachments` — reservado para futuras fotos em missões
- Não utilizado no MVP

### Edge Functions

- `on-request-assigned` — envia push notification ao motorista ao ter missão atribuída
- `update-car-status` — atualiza `status` do carro quando missão muda de estado

---

## Variáveis de ambiente

### Flutter (`--dart-define`)

| Variável | Uso |
|----------|-----|
| `SUPABASE_URL` | URL do projeto Supabase |
| `SUPABASE_ANON_KEY` | Chave pública |
| `GOOGLE_MAPS_API_KEY` | API Key do Maps |

### React (`.env`)

| Variável | Uso |
|----------|-----|
| `VITE_SUPABASE_URL` | URL do projeto Supabase |
| `VITE_SUPABASE_ANON_KEY` | Chave pública |
| `VITE_GOOGLE_MAPS_API_KEY` | API Key do Maps |

---

## Monorepo sugerido

```
carros-mik-dundee/
  mobile/          # Flutter
  web/             # React
  supabase/        # migrations, seed, edge functions
  docs/            # esta documentação
```
