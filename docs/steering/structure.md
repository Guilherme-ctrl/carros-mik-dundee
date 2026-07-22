# Steering — Estrutura de Pastas

## Repositório raiz

```
carros-mik-dundee/
├── docs/
│   ├── steering/         # decisões permanentes de produto e tech
│   ├── product/          # visão, personas, domínio, flows, requisitos
│   ├── specs/            # stories AIDLC numeradas
│   └── architecture/     # modelagem, banco, realtime, GPS
├── mobile/               # Flutter app (motoristas)
├── web/                  # React app (Mesa Central + Líderes)
└── supabase/             # migrations, seed, edge functions
```

---

## mobile/ — Flutter

```
mobile/
├── lib/
│   ├── main.dart
│   ├── app_widget.dart
│   ├── app_module.dart
│   ├── core/
│   │   ├── core_module.dart
│   │   ├── config/
│   │   │   └── app_config.dart       # SUPABASE_URL, ANON_KEY, MAPS_KEY
│   │   ├── supabase/
│   │   │   └── supabase_client.dart  # singleton inicializado em main.dart
│   │   ├── services/
│   │   │   ├── location_service.dart # GPS background + publish para Supabase
│   │   │   └── push_service.dart     # FCM ou local notifications
│   │   └── errors/
│   │       ├── exceptions.dart
│   │       └── failures.dart
│   ├── features/
│   │   ├── auth/
│   │   │   └── [domain/data/presentation + auth_module.dart]
│   │   ├── missions/                 # missões atribuídas ao motorista
│   │   │   └── [domain/data/presentation + missions_module.dart]
│   │   ├── location/                 # transmissão de GPS
│   │   │   └── [domain/data/presentation + location_module.dart]
│   │   └── notifications/
│   │       └── [domain/data/presentation + notifications_module.dart]
│   └── shared/
│       ├── themes/
│       │   ├── app_colors.dart       # Rosa primário + paleta operacional
│       │   ├── app_text_styles.dart
│       │   ├── app_theme.dart
│       │   └── app_motion.dart
│       └── widgets/                  # widgets reutilizáveis cross-feature
├── assets/
│   ├── brand/
│   │   ├── logo.svg                  # Jacaré + Carros Mik Dundee
│   │   └── icon.png
│   └── images/
├── android/
├── ios/
├── test/
└── pubspec.yaml
```

---

## web/ — React

```
web/
├── src/
│   ├── main.tsx
│   ├── App.tsx
│   ├── lib/
│   │   ├── supabase.ts               # createClient singleton
│   │   └── queryClient.ts            # TanStack Query config
│   ├── features/
│   │   ├── auth/
│   │   │   ├── LoginPage.tsx
│   │   │   └── useAuth.ts
│   │   ├── dashboard/                # Mesa Central — visão operacional
│   │   │   ├── DashboardPage.tsx
│   │   │   ├── RequestsPanel.tsx
│   │   │   ├── CarsPanel.tsx
│   │   │   └── MapPanel.tsx
│   │   ├── requests/                 # Líder de Mesa — abertura de solicitação
│   │   │   ├── NewRequestPage.tsx
│   │   │   ├── RequestDetailPage.tsx
│   │   │   └── useRequests.ts
│   │   ├── assignment/               # Mesa Central — atribuição de carro
│   │   │   └── useAssignment.ts
│   │   ├── leaders/                  # CRUD de líderes
│   │   │   ├── LeadersPage.tsx
│   │   │   └── useLeaders.ts
│   │   └── cars/                     # CRUD de carros
│   │       ├── CarsPage.tsx
│   │       └── useCars.ts
│   ├── shared/
│   │   ├── components/
│   │   │   ├── StatusBadge.tsx
│   │   │   ├── MapView.tsx
│   │   │   └── WhatsAppShareButton.tsx
│   │   ├── hooks/
│   │   │   └── useRealtime.ts        # wrapper supabase.channel()
│   │   └── types/
│   │       └── index.ts              # tipos compartilhados
│   └── assets/
│       └── brand/
├── public/
├── index.html
├── vite.config.ts
├── tailwind.config.ts
├── tsconfig.json
└── package.json
```

---

## supabase/ — Backend

```
supabase/
├── migrations/
│   ├── 001_create_users_roles.sql
│   ├── 002_create_leaders.sql
│   ├── 003_create_cars.sql
│   ├── 004_create_requests.sql
│   ├── 005_create_request_comments.sql
│   ├── 006_create_request_history.sql
│   ├── 007_create_car_locations.sql
│   └── 008_create_notifications.sql
├── seed.sql                          # dados iniciais para teste
├── functions/
│   ├── on-request-assigned/
│   │   └── index.ts
│   └── update-car-status/
│       └── index.ts
└── config.toml
```
