# Tasks — 027 Badge de Mensagens Não Lidas nos Cards de Solicitação

## Supabase

- [ ] **T27.1** Verificar (e implementar se necessário) que a trigger/Edge Function de `comment_added` insere notificações para todos os envolvidos na solicitação exceto o autor — pré-requisito para que os dados existam
- [ ] **T27.2** Verificar índice em `notifications(user_id, request_id, type, read_at)` — criar se não existir:
  ```sql
  CREATE INDEX IF NOT EXISTS idx_notifications_unread_chat
    ON notifications (user_id, request_id, type, read_at)
    WHERE type = 'comment_added' AND read_at IS NULL;
  ```

## React

- [ ] **T27.3** Criar `web/src/features/notifications/useUnreadMessageCounts.ts`:
  - Query inicial com `.select('request_id').eq('user_id', userId).eq('type', 'comment_added').is('read_at', null)`
  - Reduzir resultado para `{ [requestId]: count }`
  - Subscription Realtime em `notifications` para o usuário: ao INSERT (nova notificação) incrementar; ao UPDATE com `read_at` preenchido decrementar

- [ ] **T27.4** Criar `web/src/features/notifications/notificationsService.ts` com `markChatAsRead(requestId)`:
  ```ts
  await supabase
    .from('notifications')
    .update({ read_at: new Date().toISOString() })
    .eq('user_id', userId)
    .eq('request_id', requestId)
    .eq('type', 'comment_added')
    .is('read_at', null)
  ```

- [ ] **T27.5** Em `RequestCard.tsx`: adicionar prop `unreadCount?: number` e renderizar badge:
  ```tsx
  {unreadCount && unreadCount > 0 && (
    <span className="absolute -top-1 -right-1 bg-red-500 text-white text-xs rounded-full w-5 h-5 flex items-center justify-center">
      {unreadCount > 9 ? '9+' : unreadCount}
    </span>
  )}
  ```
  O container pai do card deve ter `relative` para o posicionamento absoluto funcionar

- [ ] **T27.6** Em `RequestsPanel.tsx` (operador): invocar `useUnreadMessageCounts()` e passar `unreadCount={counts[request.id]}` para cada `RequestCard`

- [ ] **T27.7** Na visão do líder (localizar o componente de lista de solicitações): mesma integração do T27.6

- [ ] **T27.8** Em `RequestDetailSidebar.tsx` (ou componente equivalente): chamar `markChatAsRead(request.id)` no `useEffect` ao montar ou ao `request.id` mudar

## Testes manuais

- [ ] **T27.9** Logar como motorista no Flutter → enviar mensagem em uma solicitação → verificar que badge aparece no card correspondente no dashboard do operador (web) sem reload
- [ ] **T27.10** Clicar no card para abrir detalhe → badge desaparece
- [ ] **T27.11** Recarregar a página → badge persiste (dados do banco)
- [ ] **T27.12** Logar como líder → receber mensagem → badge aparece na visão do líder também
