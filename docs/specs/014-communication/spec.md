# 014 — Comunicação por Comentários

## Contexto

Durante a execução de uma missão, pode ser necessário trocar informações: o motorista informa que o local está fechado, o líder atualiza o objetivo, a Mesa Central passa uma observação. Comentários na solicitação criam uma timeline de comunicação rastreável.

## Objetivo

Sistema de comentários por solicitação visível por todos os envolvidos e atualizado em tempo real.

## Problema

Hoje essas trocas acontecem por WhatsApp — sem registro, sem contexto, misturado com dezenas de outras mensagens.

## Escopo

- Caixa de comentário no detalhe de solicitação (web e mobile)
- Timeline de comentários com autor, horário e texto
- Atualização em tempo real
- Botão de WhatsApp para ligação/chat direta com participantes (complementar)

## Fora do escopo

- Edição ou exclusão de comentários
- Reações a comentários
- Threads/respostas encadeadas
- Menções (@usuario)

## Regras de negócio

- RN-14.1: Comentários só podem ser criados, nunca editados ou deletados
- RN-14.2: Mesa Central pode comentar em qualquer solicitação
- RN-14.3: Líder pode comentar apenas nas próprias solicitações
- RN-14.4: Motorista pode comentar apenas nas missões atribuídas ao próprio carro
- RN-14.5: `author_name` desnormalizado no momento da inserção (não depende de join para exibir)
- RN-14.6: Comentários exibidos em ordem cronológica ASC
- RN-14.7: Botão "Ligar" abre discagem com número do piloto ou líder

## Critérios de aceite

- [ ] Caixa de texto + botão "Comentar" visível no detalhe de solicitação (web e mobile)
- [ ] Comentário aparece na timeline imediatamente após envio
- [ ] Todos os envolvidos veem novo comentário em < 3 segundos via Realtime
- [ ] Timeline exibe: foto/iniciais do autor, nome, horário (GMT-3) e texto
- [ ] Scroll automático para o último comentário ao abrir e ao receber novo
- [ ] Botões "Ligar para Piloto" e "Ligar para Líder" com `url_launcher` / `tel:` link
- [ ] Campo vazio ao enviar: não faz nada (sem erro)
- [ ] Comentários não desaparecem ao sair e voltar da tela

## Checklist técnico

### Supabase

- [ ] Confirmar que `request_comments` migration foi criada na story 006 (ou criar aqui: `009_create_request_comments.sql`)
- [ ] Confirmar RLS conforme database.md

### Flutter

- [ ] Criar use cases `GetComments(requestId)` e `AddComment(requestId, content)` em `MissionsModule`
- [ ] Subscription Realtime em `request_comments WHERE request_id = ?`
- [ ] Criar `CommentsSection` widget com lista + campo de entrada
- [ ] Criar `CommentBubble` widget com iniciais/nome, horário e texto
- [ ] Adicionar `CommentsSection` na tela de detalhe de missão
- [ ] Botões "Ligar para Piloto" e "Ligar para Líder" via `tel:` URL scheme

### React

- [ ] Hook `useComments(requestId)` com query inicial + Realtime subscription
- [ ] Mutation `addComment(requestId, content)`
- [ ] Criar `CommentsPanel.tsx` com lista + input na `RequestDetailSidebar`
- [ ] Auto-scroll para último comentário
- [ ] Botões de contato direto (WhatsApp ou ligação) no painel

## Riscos

- Volume de comentários por solicitação pode ser alto em missões complexas — limitar exibição a 50 mais recentes se necessário

## Observações para code review

- `author_name` deve ser preenchido no momento do INSERT (não via join) — usar `SELECT full_name FROM profiles WHERE id = auth.uid()` antes de inserir, ou via trigger
- Realtime de comentários deve ser um canal separado do canal de status da solicitação
