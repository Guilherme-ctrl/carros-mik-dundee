# 016 — Observabilidade

## Contexto

O sistema opera durante um evento ao vivo de alta pressão. Se algo der errado durante a gincana, precisamos saber o que aconteceu rapidamente. Não há equipe de DevOps no evento — a observabilidade deve ser mínima mas efetiva.

## Objetivo

Configurar observabilidade mínima suficiente para diagnosticar e corrigir problemas durante o evento.

## Problema

Sem logs e monitoramento, um bug durante a gincana pode levar minutos para ser diagnosticado — tempo crítico durante uma operação ao vivo.

## Escopo

- Sentry como plataforma central de observabilidade (Flutter + React)
- Logs de Edge Functions no painel Supabase (complementar)
- Error logging no Flutter via Sentry SDK (`sentry_flutter`)
- Error logging no React via Sentry SDK (`@sentry/react`)
- Health check manual: checklist pré-evento
- Painel Sentry como dashboard principal de erros

## Fora do escopo

- Datadog ou outras ferramentas externas de APM além do Sentry
- Alertas automáticos por e-mail/SMS
- Dashboard customizado de métricas de negócio

## Regras de negócio

- RN-16.1: Erros de Edge Function devem ser logados com `request_id` e `car_id` para correlação; exceptions devem ser capturadas pelo Sentry via `Sentry.captureException`
- RN-16.2: App Flutter não deve crashar silenciosamente — erros não capturados devem exibir tela amigável e ser reportados ao Sentry
- RN-16.3: Checklist pré-evento deve ser executado 1 hora antes do início
- RN-16.4: DSN do Sentry deve ser configurado via variável de ambiente (`SENTRY_DSN`), nunca hardcoded
- RN-16.5: Dados sensíveis (senhas, tokens) não devem ser incluídos nos eventos enviados ao Sentry

## Critérios de aceite

- [ ] Sentry configurado no projeto Flutter (`sentry_flutter`) e inicializado em `main.dart`
- [ ] Sentry configurado no projeto React (`@sentry/react`) com `ErrorBoundary` integrado
- [ ] `FlutterError.onError` e `PlatformDispatcher.instance.onError` encaminham para Sentry e exibem tela de erro genérica
- [ ] Erros de Edge Function capturados com `try/catch` e enviados ao Sentry via SDK
- [ ] Logs de Edge Functions acessíveis no painel Supabase → Functions → Logs (fallback)
- [ ] Checklist pré-evento documentado e executável em < 10 minutos
- [ ] Instruções de diagnóstico de problemas comuns documentadas no runbook

## Checklist técnico

- [ ] Criar projeto no Sentry e obter DSN
- [ ] Adicionar `sentry_flutter` ao `pubspec.yaml` do Flutter
- [ ] Inicializar Sentry em `main.dart` com `SentryFlutter.init` envolvendo `runApp`
- [ ] Configurar `FlutterError.onError` para enviar ao Sentry e exibir `ErrorPage`
- [ ] Configurar `PlatformDispatcher.instance.onError` para erros assíncronos
- [ ] Criar `mobile/lib/core/errors/error_page.dart` com mensagem amigável
- [ ] Adicionar `@sentry/react` ao `package.json` do projeto React
- [ ] Inicializar Sentry no entry point do React com `Sentry.init`
- [ ] Integrar `Sentry.ErrorBoundary` nas rotas críticas (já cobertas pela story 015)
- [ ] Adicionar `try/catch` com `Sentry.captureException` em todas as Edge Functions
- [ ] Configurar variável de ambiente `SENTRY_DSN` nos ambientes de desenvolvimento e produção
- [ ] Criar `docs/runbook.md` com checklist pré-evento, diagnósticos comuns e link para painel Sentry

## Riscos

- Sem alertas automáticos configurados, problemas serão detectados ao acessar o painel Sentry manualmente
- DSN exposto em bundle mobile pode ser mitigado com `allowedUrls` e rate limiting no Sentry

## Observações para code review

- Logs de Edge Function devem incluir `request_id` e `car_id` para correlação
- Não logar dados sensíveis (senhas, tokens) em nenhum evento Sentry
- `beforeSend` pode ser usado no Sentry para filtrar eventos com dados sensíveis
