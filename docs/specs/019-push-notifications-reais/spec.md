# 019 — Push Notifications Reais (FCM + APNs)

## Contexto

O spec 012 implementou notificações in-app e locais (app aberto ou em background). Motoristas com o app **fechado** não recebem nenhum aviso quando uma missão é atribuída. Em campo, é comum o motorista colocar o celular no bolso com o app fechado entre uma missão e outra.

> Esta spec supera a decisão de OQ-07 ("apenas Realtime no MVP") — push real via FCM/APNs é necessário para garantir que nenhuma missão seja perdida.

## Objetivo

Enviar push notification real (app fechado) ao motorista assim que um carro é atribuído a uma solicitação, usando Firebase Cloud Messaging (FCM) para Android e APNs para iOS.

## Problema

Sem push real, um motorista com o app fechado nunca recebe a missão. A operação fica refém de o motorista manter o app sempre aberto.

## Escopo

- Registro do token FCM no login e na inicialização do app
- Token salvo na tabela `profiles` (nova coluna `push_token`)
- Edge Function `on-request-assigned` estendida para disparar push via FCM HTTP v1 API
- Push recebido abre o app na tela de detalhe da missão
- Configuração APNs via chave disponível (`AuthKey_K44R29RA89.p8`) no Firebase Console

## Fora do escopo

- Push para Líderes de Mesa (usam web; web push tem configuração mais complexa)
- Push para comentários ou mudanças de status além de `mission_assigned`
- Contagem de badge no ícone do app
- Push para motoristas offline (`car.operational_status = offline`)

## Regras de negócio

- RN-19.1: Push disparado exclusivamente no evento `mission_assigned` (status passa para `car_assigned`)
- RN-19.2: Push enviado apenas ao `driver_user_id` do carro atribuído
- RN-19.3: Se o `push_token` do motorista estiver nulo ou expirado, logar erro e não bloquear o fluxo de atribuição
- RN-19.4: Token FCM atualizado a cada login e a cada inicialização do app com app aberto
- RN-19.5: Payload do push inclui: `request_id`, número da prova, etapa, endereço resumido e objetivo (truncado em 100 chars)
- RN-19.6: Toque na notificação navega para `/missions/:request_id` e marca a notificação in-app como lida

## Critérios de aceite

- [ ] Motorista com app **fechado** no Android recebe push em < 10 segundos após atribuição
- [ ] Motorista com app **fechado** no iOS recebe push em < 10 segundos após atribuição
- [ ] Toque na notificação abre o app direto na tela de detalhe da missão
- [ ] Se o app estiver aberto, o push não exibe banner duplicado (já existe o local notification do spec 012)
- [ ] Token inválido não impede a conclusão do despacho — apenas loga o erro
- [ ] Token é atualizado automaticamente após refresh do Firebase (token rotation)

## Checklist técnico

### Firebase / Supabase

- [ ] Criar projeto no Firebase Console (ou usar existente) e habilitar FCM
- [ ] Fazer upload da chave APNs (`AuthKey_K44R29RA89.p8`) no Firebase Console → Project Settings → Cloud Messaging → Apple app
- [ ] Obter `FIREBASE_PROJECT_ID`, `FIREBASE_CLIENT_EMAIL`, `FIREBASE_PRIVATE_KEY` (service account) e adicionar como secrets do Supabase
- [ ] Criar `supabase/migrations/XXX_add_push_token_to_profiles.sql` adicionando coluna `push_token text` à tabela `profiles`
- [ ] Estender `supabase/functions/on-request-assigned/index.ts` para:
  1. Buscar `push_token` do `driver_user_id` em `profiles`
  2. Chamar FCM HTTP v1 API (`https://fcm.googleapis.com/v1/projects/{id}/messages:send`)
  3. Logar falha sem lançar exceção

### Flutter

- [ ] Adicionar `firebase_core` e `firebase_messaging` ao `pubspec.yaml`
- [ ] Criar `google-services.json` (Android) e `GoogleService-Info.plist` (iOS) no projeto
- [ ] Inicializar Firebase em `main.dart` antes de `runApp`
- [ ] Solicitar permissão de notificação ao primeiro login (`messaging.requestPermission()`)
- [ ] Registrar token: `FirebaseMessaging.instance.getToken()` → chamar use case `UpdatePushToken`
- [ ] Criar use case `UpdatePushToken(token)` que faz `UPSERT` em `profiles.push_token`
- [ ] Ouvir renovação automática de token: `FirebaseMessaging.instance.onTokenRefresh`
- [ ] Handler de push em background: `FirebaseMessaging.onBackgroundMessage` → navegar para missão ao tocar
- [ ] Handler de push em foreground: suprimir banner (já existe notificação local do spec 012)
- [ ] Configurar `AndroidManifest.xml` com permissões de notificação e canal de alta prioridade
- [ ] Configurar `Info.plist` com `UIBackgroundModes: remote-notification`

## Riscos

- FCM HTTP v1 API requer autenticação OAuth2 (service account) — a Edge Function precisa gerar o JWT localmente (sem biblioteca dedicada, pode usar `crypto` do Deno)
- Token APNs tem validade — Firebase lida com a renovação, mas o service account do Firebase deve ter permissão de FCM Admin
- Dispositivos iOS em modo de não-perturbe ou sem permissão de notificação não recebem push — sem alternativa técnica

## Observações para code review

- A Edge Function deve usar `SUPABASE_SERVICE_ROLE_KEY` para ler `profiles.push_token` (bypass RLS)
- Nunca logar o conteúdo do `push_token` completo em produção
- O handler de background no Flutter deve ser uma função top-level (não um método de classe) — requisito do `firebase_messaging`
