# 027 — Badge de Mensagens Não Lidas nos Cards de Solicitação

## Contexto

O spec 021 (Chat por Solicitação) implementou UX de chat com Realtime. O spec 012 (Notificações) previu `RN-12.3: Comentário novo → criar notificação para todos os envolvidos (exceto quem comentou)`. Apesar disso, os cards de solicitação no dashboard do operador e na visão do líder não exibem nenhum indicador visual de mensagens não lidas. O usuário só descobre que há mensagem nova ao abrir o detalhe da solicitação.

## Objetivo

Exibir um badge com contador de mensagens não lidas em cada card de solicitação nas telas onde o chat é acessível (operador e líder).

## Problema

Sem indicador visual, mensagens do motorista podem passar despercebidas durante o evento — criando falha de comunicação operacional.

## Escopo

- Badge com contador em `RequestCard` (painel do operador)
- Badge com contador nos cards de solicitação da visão do líder
- Fonte de dados: notificações do tipo `comment_added` não lidas (`read_at IS NULL`) da tabela `notifications` (spec 012)
- Badge some quando o usuário abre o detalhe da solicitação (chat se torna "lido")

## Fora do escopo

- Notificação sonora ou push ao receber mensagem (coberto pela spec 019)
- Indicador de "digitando..."
- Marcação manual de "lido" sem abrir o chat
- Badge no app Flutter (motorista vê uma solicitação por vez; o contexto é diferente)

## Regras de negócio

- RN-27.1: Badge exibe o número de notificações `type = 'comment_added'` com `read_at IS NULL` para `user_id = auth.uid()` agrupadas por `request_id`
- RN-27.2: Badge visível apenas quando contador > 0; sem badge para solicitações sem mensagens não lidas
- RN-27.3: Ao abrir o detalhe de uma solicitação (sidebar ou página), marcar todas as notificações `comment_added` daquela solicitação como lidas (`read_at = now()`) para o usuário atual
- RN-27.4: O badge atualiza em tempo real via Realtime na tabela `notifications` — nova mensagem deve incrementar o badge sem reload
- RN-27.5: A leitura do badge não deve impactar a performance do carregamento da lista de solicitações — usar query separada e paralela

## Critérios de aceite

- [ ] Card de solicitação com mensagem não lida exibe badge com o número correto
- [ ] Card de solicitação sem mensagem não lida não exibe badge
- [ ] Abrir detalhe da solicitação → badge some do card
- [ ] Motorista envia mensagem → badge aparece no card do operador e do líder em < 3 segundos (Realtime)
- [ ] Badge reflete o contador correto quando há múltiplas mensagens não lidas
- [ ] Ao recarregar a página, badge persiste corretamente (dados do banco)

## Checklist técnico

### Supabase

- [ ] Verificar que a Edge Function / trigger de `comment_added` (spec 012, RN-12.3) está ativa e inserindo notificações para todos os envolvidos — se não estiver implementada, implementar agora como pré-requisito
- [ ] Confirmar que a tabela `notifications` tem índice em `(user_id, request_id, type, read_at)` para a query de contagem ser eficiente

### React

- [ ] Criar hook `useUnreadMessageCounts(): Record<string, number>` em `web/src/features/notifications/useUnreadMessageCounts.ts`:
  - Query inicial: `SELECT request_id, COUNT(*) FROM notifications WHERE user_id = auth.uid() AND type = 'comment_added' AND read_at IS NULL GROUP BY request_id`
  - Subscription Realtime na tabela `notifications` para o usuário atual: ao receber INSERT/UPDATE, recalcular o mapa
  - Retornar objeto `{ [requestId]: unreadCount }`
- [ ] Em `RequestCard.tsx`: receber prop `unreadCount?: number` e renderizar badge quando `unreadCount > 0`:
  - Badge: círculo vermelho com número branco, posicionado no canto superior direito do card
  - Estilo: `absolute -top-1 -right-1 bg-red-500 text-white text-xs rounded-full w-5 h-5 flex items-center justify-center`
- [ ] Em `RequestsPanel.tsx` (operador) e na visão do líder: consumir `useUnreadMessageCounts()` e passar `unreadCount={counts[request.id]}` para cada `RequestCard`
- [ ] Criar função `markChatAsRead(requestId: string): Promise<void>` em `web/src/features/notifications/notificationsService.ts`:
  - `UPDATE notifications SET read_at = now() WHERE user_id = auth.uid() AND request_id = ? AND type = 'comment_added' AND read_at IS NULL`
- [ ] Chamar `markChatAsRead(requestId)` ao abrir o detalhe de uma solicitação (`RequestDetailSidebar` ao montar ou ao ser chamado com novo `requestId`)

## Riscos

- Se a trigger de `comment_added` (spec 012) não foi implementada, o badge sempre ficará em zero — verificar existência da notificação antes de começar o frontend
- Subscription Realtime em `notifications` pode receber todos os eventos do usuário — filtrar no handler para atualizar apenas o `request_id` afetado

## Observações para code review

- `useUnreadMessageCounts` deve ser chamado uma única vez no nível do painel, não dentro de cada `RequestCard` — evitar N subscriptions para N cards
- `markChatAsRead` é uma mutation que afeta apenas o usuário atual — nenhum outro usuário vê o badge some
- Não usar `invalidateQueries` para atualizar o badge — atualizar o estado local diretamente para resposta imediata
