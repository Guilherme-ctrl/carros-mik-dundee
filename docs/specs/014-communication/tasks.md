# Tasks — 014 Comunicação por Comentários

## Supabase

- [ ] **T14.1** Verificar/criar `supabase/migrations/009_create_request_comments.sql` com RLS conforme database.md
- [ ] **T14.2** Criar view ou trigger para popular `author_name` no INSERT de comentário

## Flutter

- [ ] **T14.3** Criar entidade `Comment` em `features/missions/domain/entities/`
- [ ] **T14.4** Criar use case `GetComments(requestId)` e `AddComment(requestId, content, authorName)`
- [ ] **T14.5** Adicionar subscription Realtime em `request_comments` filtrada por `request_id`
- [ ] **T14.6** Criar `CommentsSection` widget com `ListView` de comentários + `TextField` + botão enviar
- [ ] **T14.7** Criar `CommentBubble` widget com avatar (iniciais), nome, horário e texto
- [ ] **T14.8** Auto-scroll para último item ao abrir e ao receber novo comentário
- [ ] **T14.9** Adicionar `CommentsSection` na tela de detalhe de missão (abaixo dos campos da missão)
- [ ] **T14.10** Adicionar botão "Ligar para Líder" via `url_launcher` com `tel:{phone}`

## React

- [ ] **T14.11** Criar `web/src/features/requests/useComments.ts` com query + Realtime
- [ ] **T14.12** Criar `CommentsPanel.tsx` com timeline + campo de entrada
- [ ] **T14.13** Mutation `addComment` com `author_name` do usuário atual
- [ ] **T14.14** Auto-scroll para último comentário
- [ ] **T14.15** Adicionar `CommentsPanel` na `RequestDetailSidebar`
- [ ] **T14.16** Botões "Ligar para Piloto" e "Ligar para Líder" como links `tel:` no painel
- [ ] **T14.17** Testar: comentário no web aparece no mobile em < 3 segundos
