# Tasks — 021 Chat por Solicitação

## Flutter

- [x] **T21.1** Refatorar `CommentBubble` widget: adicionar prop `isOwn: bool` e aplicar alinhamento e cor conforme spec
- [x] **T21.2** Suprimir nome do autor em `CommentBubble` quando `isOwn == true`
- [x] **T21.3** Implementar agrupamento por autor consecutivo em `CommentsSection`: comparar `comment.authorId` com o item anterior; passar `showAuthor: bool` para `CommentBubble`
- [x] **T21.4** Garantir que `ScrollController.animateTo(max)` é chamado ao: abrir a tela, receber item novo no `StreamBuilder`, pressionar botão enviar
- [ ] **T21.5** Validar que o `TextField` de entrada permanece visível ao scrollar a lista (usar `Column` + `Expanded` + `TextField` fora do scroll)

## React

- [x] **T21.6** Refatorar `CommentsPanel.tsx`: aplicar classes Tailwind para bolhas alinhadas à direita (próprias) e à esquerda (alheias)
- [x] **T21.7** Exibir nome do autor apenas acima de mensagens alheias; suprimir em mensagens próprias
- [x] **T21.8** Implementar agrupamento por autor consecutivo: derivar `showAuthor: boolean` para cada mensagem
- [x] **T21.9** Adicionar `ref` no último item da lista e chamar `scrollIntoView({ behavior: 'smooth' })` em: mount, nova mensagem via Realtime, envio
- [x] **T21.10** Aplicar `position: sticky; bottom: 0` no container do campo de entrada para manter sempre visível

## Testes manuais

- [ ] **T21.11** Abrir chat com histórico → scroll vai direto para o final
- [ ] **T21.12** Líder envia mensagem → aparece à direita; motorista vê à esquerda com nome em < 3 s
- [ ] **T21.13** Motorista envia mensagem → aparece à direita no mobile; líder e operador veem à esquerda na web
- [ ] **T21.14** Enviar mensagem vazia → nada acontece, sem erro visual
