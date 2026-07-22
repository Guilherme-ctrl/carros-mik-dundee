# Tasks — 016 Observabilidade

## Setup Sentry

- [ ] **T16.1** Criar projeto no Sentry (ou reutilizar existente) e obter o DSN
- [ ] **T16.2** Adicionar variável de ambiente `SENTRY_DSN` nos arquivos `.env` do Flutter e do React (não commitar o valor real — usar `.env.example` com placeholder)

## Flutter

- [ ] **T16.3** Adicionar dependência `sentry_flutter` ao `mobile/pubspec.yaml`
- [ ] **T16.4** Inicializar Sentry em `mobile/lib/main.dart` com `SentryFlutter.init` envolvendo `runApp`; ler DSN de variável de ambiente via `--dart-define` ou `flutter_dotenv`
- [ ] **T16.5** Configurar `FlutterError.onError` em `main.dart` para enviar erro ao Sentry (`Sentry.captureException`) e exibir `ErrorPage`
- [ ] **T16.6** Configurar `PlatformDispatcher.instance.onError` para erros assíncronos não capturados
- [ ] **T16.7** Criar `mobile/lib/core/errors/error_page.dart` com mensagem "Algo deu errado. Feche e abra o app." exibida em caso de crash não tratado

## React (Web)

- [ ] **T16.8** Adicionar dependência `@sentry/react` ao `package.json` do projeto web
- [ ] **T16.9** Inicializar Sentry no entry point do React com `Sentry.init`; ler DSN de variável de ambiente (`VITE_SENTRY_DSN` ou equivalente)
- [ ] **T16.10** Integrar `Sentry.ErrorBoundary` (ou o `ErrorBoundary` customizado da story 015 com `captureException`) nas rotas críticas

## Edge Functions (Supabase)

- [ ] **T16.11** Adicionar `try/catch` com `console.error` estruturado em todas as Edge Functions (incluir `request_id`, `car_id`, `error.message`)
- [ ] **T16.12** Avaliar uso do Sentry SDK para Deno (`@sentry/deno`) nas Edge Functions para centralizar erros no mesmo painel; implementar se viável dentro do escopo do evento

## Runbook e validação

- [ ] **T16.13** Criar `docs/runbook.md` com:
  - Checklist pré-evento (testar login, GPS, solicitação, atribuição, WhatsApp)
  - Diagnósticos de problemas comuns (GPS não transmite, missão não aparece, etc.)
  - Como acessar logs no painel Sentry e no painel Supabase → Functions → Logs
  - Contato de emergência técnica durante o evento
- [ ] **T16.14** Testar acesso ao painel Sentry e verificar que erros de teste chegam corretamente (disparar `throw Error('sentry-test')` manualmente)
- [ ] **T16.15** Verificar que o `ErrorBoundary` React (story 015) está cobrindo rotas críticas e integrado ao Sentry
