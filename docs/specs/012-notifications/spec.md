# 012 — Notificações

## Contexto

O motorista precisa ser alertado imediatamente quando uma missão é atribuída ao seu carro, mesmo que o app esteja em background. O Líder de Mesa precisa saber quando o status da sua solicitação muda.

## Objetivo

Sistema de notificações in-app via Supabase Realtime + notificações locais no mobile para alertas urgentes.

## Problema

Sem notificação, o motorista pode não perceber que recebeu uma missão (app minimizado). O líder pode não saber que sua solicitação foi atendida.

## Escopo

- Notificações criadas no banco pela Edge Function `on-request-assigned`
- Notificação local Flutter ao receber nova missão via Realtime
- Lista de notificações no app mobile
- Notificações web via toast ao líder quando status da solicitação muda
- Badge de notificações não lidas

## Fora do escopo

- Push notifications FCM (requer configuração Firebase — ver open-questions OQ-07)
- Notificações por email
- Notificações para todos os usuários (broadcast)

## Regras de negócio

- RN-12.1: Ao atribuir missão: criar notificação para `driver_user_id` do carro
- RN-12.2: Ao mudar status de solicitação: criar notificação para `leader_user_id`
- RN-12.3: Comentário novo: criar notificação para todos os envolvidos (exceto quem comentou)
- RN-12.4: Notificações não lidas exibem badge com contador
- RN-12.5: `read_at` preenchido ao visualizar ou tocar na notificação
- RN-12.6: Notificações locais (vibração + som) apenas para `mission_assigned` no mobile

## Critérios de aceite

- [ ] Motorista com app aberto recebe notificação local (vibração + banner) quando missão é atribuída
- [ ] Motorista com app minimizado (background): sem notificação push no MVP, mas ao abrir app, missão aparece
- [ ] Líder vê toast no browser quando sua solicitação muda de status
- [ ] Lista de notificações no app mobile exibe histórico com data e status
- [ ] Tocar em notificação navega para detalhe da missão
- [ ] Badge de não lidas atualizado em tempo real
- [ ] Marcar como lida ao visualizar detalhes

## Checklist técnico

### Supabase

- [ ] Criar `supabase/migrations/008_create_notifications.sql` com tabela e RLS
- [ ] Criar `supabase/functions/on-request-assigned/index.ts` que insere notificação ao mudar para `car_assigned`
- [ ] Criar Database Webhook para trigger `on-request-assigned` na mudança de status em `requests`
- [ ] Criar Edge Function `on-status-updated` para notificar líder em mudanças de status

### Flutter

- [ ] Adicionar `flutter_local_notifications` ao `pubspec.yaml`
- [ ] Criar `NotificationsModule` em `features/notifications/`
- [ ] Criar use case `GetMyNotifications` e `MarkAsRead`
- [ ] Criar `NotificationsCubit` com subscription Realtime em `notifications WHERE user_id = auth.uid()`
- [ ] Ao receber nova `mission_assigned` via Realtime: disparar local notification com `flutter_local_notifications`
- [ ] Criar `NotificationsPage` com lista de notificações
- [ ] Badge no app bar com contador de não lidas
- [ ] Tocar em notificação: `MarkAsRead` + navegar para missão

### React

- [ ] Hook `useNotifications` com Realtime subscription
- [ ] Toast `react-hot-toast` ao receber evento de mudança de status da solicitação
- [ ] Toast com link para abrir detalhe da solicitação

## Riscos

- Sem FCM, motorista com app fechado não recebe notificação — documentar limitação
- `flutter_local_notifications` requer configuração de canal Android e permissão iOS

## Observações para code review

- Edge Functions devem usar `SUPABASE_SERVICE_ROLE_KEY` para inserir notificações (bypass RLS)
- Local notification não deve ser disparada se app está em foreground com a missão já visível
