# Tasks — 012 Notificações

## Supabase

- [ ] **T12.1** Criar `supabase/migrations/008_create_notifications.sql` com tabela, enum e RLS
- [ ] **T12.2** Criar `supabase/functions/on-request-assigned/index.ts` que cria notificação `mission_assigned` para o motorista
- [ ] **T12.3** Criar `supabase/functions/on-status-updated/index.ts` que cria notificação `status_updated` para o líder
- [ ] **T12.4** Configurar Database Webhooks no painel Supabase para disparar as Edge Functions
- [ ] **T12.5** Testar Edge Functions localmente com `supabase functions serve`

## Flutter

- [ ] **T12.6** Adicionar `flutter_local_notifications` ao `pubspec.yaml`
- [ ] **T12.7** Configurar canal Android de notificação com alta prioridade em `MainActivity.kt`
- [ ] **T12.8** Configurar permissão iOS em `Info.plist`
- [ ] **T12.9** Criar `NotificationsModule` com estrutura Clean Architecture
- [ ] **T12.10** Criar entidade `AppNotification` e use cases `GetMyNotifications`, `MarkAsRead`, `WatchNotifications`
- [ ] **T12.11** Criar `NotificationsCubit` com subscription Realtime em `notifications`
- [ ] **T12.12** Ao receber `mission_assigned` via Realtime: disparar local notification
- [ ] **T12.13** Criar `NotificationsPage` com lista chronológica e badge de não lidas
- [ ] **T12.14** Tocar em notificação: chamar `MarkAsRead` e navegar para `/missions/`
- [ ] **T12.15** Badge com contador de não lidas no app bar da `MissionsPage`

## React

- [ ] **T12.16** Criar `web/src/features/notifications/useNotifications.ts` com Realtime
- [ ] **T12.17** Exibir toast `react-hot-toast` ao receber `status_updated` com link para solicitação
- [ ] **T12.18** Testar: atribuir missão → motorista vê notificação local no app
- [ ] **T12.19** Testar: motorista atualiza status → líder vê toast no browser
