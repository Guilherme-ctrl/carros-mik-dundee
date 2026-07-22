# Carros Mik Dundee

Sistema de despacho e coordenação de carros de apoio para a **Gincana Mik
Dundee**, um evento de gincana (caça ao tesouro) realizado em Blumenau.
Durante o evento, **Líderes** de equipes abrem solicitações que precisam de
um carro de apoio e motorista; a **Mesa Central** coordena a frota; e os
**motoristas / equipes de carro** executam as missões em campo.

Este repositório reúne **duas aplicações independentes** que compartilham um
único backend Supabase — cada uma construída, testada e implantada de forma
autônoma.

| Aplicação | Diretório | Público | Papel |
|---|---|---|---|
| App do motorista | `apps/flutter_app/` | Motoristas / equipes de carro | Execução em campo: missões, GPS, desfechos, notificações |
| Dashboard de operação | `apps/web_app/` | Mesa Central + Líderes | Despacho, monitoramento ao vivo, atribuição de carros, administração |
| Backend compartilhado | `supabase/` | Ambas as apps | Postgres, Auth, Realtime, Edge Functions (fonte única da verdade) |

## Estrutura do repositório

```
carros-mik-dundee/
├── apps/
│   ├── flutter_app/   # App Flutter dos motoristas (ver apps/flutter_app/README.md)
│   └── web_app/       # Dashboard React + Vite (ver apps/web_app/README.md)
├── packages/
│   └── contracts/     # Documentação (somente docs) da superfície Supabase compartilhada
├── supabase/          # Migrations, seed e Edge Functions (backend compartilhado)
├── docs/              # Documentação de produto, arquitetura e ADRs (docs/adr/)
└── README.md          # Este arquivo
```

### Regra de dependência entre pacotes

- `apps/flutter_app/` e `apps/web_app/` **NUNCA** importam um ao outro. São
  aplicações independentes que apenas convergem no backend Supabase.
- `packages/` é **somente documentação** — não contém código Dart ou
  TypeScript executável e não é dependência de build de nenhuma app. Ver
  `packages/contracts/README.md` e `docs/adr/0002-packages-contracts-docs-only.md`.
- O contrato de backend que ambas as apps assumem está descrito em
  `packages/contracts/supabase-surface.md`. O schema executável e
  autoritativo vive em `supabase/`.

## Pré-requisitos

- **Flutter SDK** ^3.9 (testado com 3.35.4) — para `apps/flutter_app/`
- **Node.js** ^18 (ou superior) + **npm** — para `apps/web_app/`
- **Supabase CLI** — para migrations e Edge Functions
- Conta no Supabase (projeto criado)
- API Key do Google Maps (Android + iOS + Web)

---

## `apps/flutter_app/` — App do motorista (Flutter)

App de campo do motorista: recebe as missões atribuídas ao seu carro,
rastreia a posição GPS, comunica progresso (status/comentários/WhatsApp) e
reporta desfechos. Arquitetura Clean + feature-first, `flutter_bloc`.

### Configuração de ambiente

O app usa `--dart-define` em tempo de compilação (sem `.env`). Crie um
arquivo `dart-define.local` (não versionado):

```
SUPABASE_URL=https://<project>.supabase.co
SUPABASE_ANON_KEY=<anon-key>
GOOGLE_MAPS_API_KEY=<maps-key>
SENTRY_DSN=<sentry-dsn>          # opcional
```

### Instalar / rodar / testar / build

```bash
cd apps/flutter_app

flutter pub get                                        # instalar dependências
flutter run --dart-define-from-file=dart-define.local  # rodar no device/emulador
flutter analyze                                        # análise estática
flutter test                                           # testes (ver nota abaixo)
flutter build apk --dart-define-from-file=dart-define.local   # build Android
flutter build ipa --dart-define-from-file=dart-define.local   # build iOS
```

> Nota: a suíte de testes atual contém apenas o template padrão do Flutter
> (`test/widget_test.dart`), que não compila contra o app real. Testes novos
> estão fora de escopo da reestruturação atual do repositório.

Configuração extra do Google Maps:

- **Android** (`apps/flutter_app/android/app/src/main/AndroidManifest.xml`):
  ```xml
  <meta-data android:name="com.google.android.geo.API_KEY"
             android:value="<GOOGLE_MAPS_API_KEY>" />
  ```
- **iOS** (`apps/flutter_app/ios/Runner/AppDelegate.swift`):
  ```swift
  GMSServices.provideAPIKey("<GOOGLE_MAPS_API_KEY>")
  ```

Detalhes específicos do app: **`apps/flutter_app/README.md`**.

---

## `apps/web_app/` — Dashboard de operação (React + Vite)

Console único de operação ao vivo para a **Mesa Central** e os **Líderes**:
cria e conduz solicitações pelo seu ciclo de vida, atribui/reatribui carros,
exibe o mapa ao vivo da frota e administra usuários, carros e líderes.
React 19 + Vite + TypeScript, Tailwind, hook-centric.

### Configuração de ambiente

Copie `apps/web_app/.env.example` para `apps/web_app/.env.local` e preencha:

```
VITE_SUPABASE_URL=https://<project>.supabase.co
VITE_SUPABASE_ANON_KEY=<anon-key>
VITE_GOOGLE_MAPS_API_KEY=<maps-key>
VITE_SENTRY_DSN=<sentry-dsn>              # opcional
```

> Aviso de segurança: `.env.example` também lista
> `VITE_SUPABASE_SERVICE_ROLE_KEY`. **Nunca** preencha uma chave
> `service_role` em código cliente — qualquer variável `VITE_` é embutida no
> bundle e exposta ao navegador. Esse item permanece como risco latente
> documentado (fora do escopo desta reestruturação).

### Instalar / rodar / testar / build

```bash
cd apps/web_app

npm install        # instalar dependências
npm run dev        # servidor de desenvolvimento (Vite + HMR)
npm run lint       # ESLint
npm run build      # type-check (tsc -b) + build de produção (vite build)
npm run preview    # pré-visualizar o build de produção
```

> Nota: não há framework de testes instalado no `web_app` no momento; não há
> script `test`. Cobertura de testes está fora do escopo da reestruturação
> atual.

Detalhes específicos do app: **`apps/web_app/README.md`**.

---

## `supabase/` — Backend compartilhado

```bash
cd supabase

supabase link --project-ref <project-ref>   # linkar ao projeto remoto
supabase db push                            # aplicar migrations
```

`supabase/` é a fonte única da verdade para schema, RPCs e Edge Functions.
Um resumo legível da superfície que as apps consomem está em
`packages/contracts/supabase-surface.md`.

---

## Decisões de arquitetura (ADRs)

- `docs/adr/0001-apps-directory-layout.md` — por que `mobile/` e `web/` viram
  `apps/flutter_app/` e `apps/web_app/`.
- `docs/adr/0002-packages-contracts-docs-only.md` — por que `packages/` é
  somente documentação, sem código compartilhado Dart/TypeScript.
