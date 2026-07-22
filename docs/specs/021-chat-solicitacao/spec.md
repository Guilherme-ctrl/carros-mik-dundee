# 021 — Chat por Solicitação

## Contexto

O spec 014 implementou um sistema de comentários por solicitação com atualização em tempo real. A UX atual é uma timeline genérica: todos os comentários aparecem iguais, sem distinção visual entre "o que eu enviei" e "o que recebi". Em campo, durante a execução de uma missão, a comunicação é urgente e a interface precisa ser imediata e legível como um chat.

## Objetivo

Substituir a UX de comentários (timeline simples) por UX de **chat** — mensagens do usuário atual alinhadas à direita, mensagens de outros à esquerda — mantendo toda a lógica de backend e Realtime existente.

## Problema

A timeline atual não deixa claro de imediato quem está falando com quem. O líder e o motorista precisam ler o nome em cada linha para orientar a leitura. UX de chat resolve isso visualmente.

## Escopo

- Refatoração visual da `CommentsSection` (Flutter) e `CommentsPanel` (React)
- Mensagens do usuário atual: alinhadas à direita, cor primária do design system
- Mensagens de outros atores: alinhadas à esquerda, cor neutra
- Nome do autor exibido apenas nas mensagens dos outros (não nas próprias)
- Auto-scroll para o final ao abrir e ao receber nova mensagem
- Participantes visíveis: todos os atores com acesso à solicitação (líder, motorista do carro atribuído, Mesa Central)
- Notificação in-app ao receber nova mensagem (via spec 012 — `comment_added`)

## Fora do escopo

- Mudança no schema do banco (reutiliza `request_comments` do spec 014 sem alteração)
- Indicador de "digitando…"
- Confirmação de leitura (lido/entregue)
- Reações, menções ou threads
- Edição ou exclusão de mensagens

## Regras de negócio

- RN-21.1: Mensagens do `auth.uid()` atual renderizadas à direita com a cor primária
- RN-21.2: Mensagens de outros renderizadas à esquerda com a cor neutra e o nome do autor no topo da bolha
- RN-21.3: Mensagens agrupadas por autor consecutivo: nome exibido apenas na primeira mensagem do grupo
- RN-21.4: Timestamp exibido em cada mensagem (formato `HH:mm`, GMT-3)
- RN-21.5: Campo de entrada fixo no rodapé, sempre visível (não desaparece ao scrollar)
- RN-21.6: Scroll automático para o final em: abertura da tela, nova mensagem recebida via Realtime, envio de mensagem própria
- RN-21.7: Todas as regras de acesso do spec 014 (RN-14.1 a RN-14.6) permanecem válidas

## Critérios de aceite

- [ ] Mensagem enviada pelo usuário atual aparece à direita com cor primária
- [ ] Mensagem de outro usuário aparece à esquerda com nome do autor e cor neutra
- [ ] Auto-scroll funciona ao abrir, ao enviar e ao receber
- [ ] Campo de entrada permanece visível e focável mesmo com lista longa
- [ ] Mensagem aparece no chat do interlocutor em < 3 segundos (Realtime)
- [ ] Enviar mensagem vazia não faz nada (sem erro, sem mensagem em branco)
- [ ] UX consistente entre web (React) e mobile (Flutter)

## Checklist técnico

### Flutter

- [ ] Refatorar `CommentBubble` widget:
  - Prop `isOwn: bool` para controlar alinhamento e cor
  - Nome do autor exibido apenas quando `!isOwn`
  - Alinhamento: `Align(alignment: isOwn ? Alignment.centerRight : Alignment.centerLeft)`
  - Cor de fundo: `Theme.primaryColor` (própria) vs `Colors.grey[800]` (alheia)
- [ ] Atualizar `CommentsSection` para passar `isOwn: comment.authorId == currentUserId` para cada `CommentBubble`
- [ ] Implementar agrupamento por autor consecutivo para suprimir nome repetido
- [ ] Garantir que `ScrollController` faz scroll para o final ao: abrir, `StreamBuilder` atualizar, botão enviar

### React

- [ ] Refatorar `CommentsPanel.tsx`:
  - Mensagens próprias: `className="self-end bg-primary text-white rounded-tl-xl rounded-bl-xl rounded-tr-sm"`
  - Mensagens alheias: `className="self-start bg-neutral-800 text-white rounded-tr-xl rounded-br-xl rounded-tl-sm"`
  - Nome do autor exibido apenas acima de mensagens alheias
- [ ] Implementar agrupamento por autor consecutivo no React (derivar da lista de comentários)
- [ ] `useEffect` com `ref.current.scrollIntoView()` em: mount, nova mensagem via Realtime, envio
- [ ] Campo de entrada com `position: sticky; bottom: 0` para permanecer visível

## Riscos

- Agrupamento por autor consecutivo pode causar bug se mensagens chegarem fora de ordem via Realtime — garantir ordenação por `created_at ASC` antes de agrupar

## Observações para code review

- Nenhuma alteração de schema ou RLS — apenas refatoração de UI
- `isOwn` deve ser computado no nível da lista, não dentro do componente de bolha
- Evitar re-render da lista inteira ao receber nova mensagem — usar `key={comment.id}` e adicionar só o novo item
