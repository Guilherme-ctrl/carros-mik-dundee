# 020 — Kanban do Líder de Mesa

## Contexto

O Líder de Mesa hoje vê suas solicitações como uma lista simples em `/requests`. Durante a gincana, uma mesa pode ter várias solicitações abertas ao mesmo tempo em diferentes estágios — algumas esperando atribuição, outras com carro a caminho, outras já concluídas. A lista plana não deixa claro o que ainda precisa de atenção.

## Objetivo

Substituir (ou complementar) a lista de solicitações do líder por um **kanban de três colunas**, agrupando as solicitações pelo estágio de andamento. Visualização em tempo real, sem interação de arrastar.

## Problema

Na lista atual, o líder precisa ler o status de cada card individualmente para entender o panorama das suas solicitações. O kanban entrega essa visão de uma só vez.

## Escopo

- Nova página `/requests/kanban` (ou substituição da `/requests` atual — a decidir por quem implementar)
- Três colunas fixas com labels e agrupamento de status
- Cards com informações resumidas da solicitação
- Atualização em tempo real via Realtime (mesmo canal existente do spec 006)
- Solicitações canceladas visíveis em "Feito" com visual diferenciado

## Fora do escopo

- Arrastar cards para mudar status (kanban é só leitura)
- Filtros por prova ou data
- App mobile (Líderes usam web no tablet)
- Paginação (volume esperado: < 20 solicitações por mesa)

## Colunas

| Coluna | Status agrupados | Cor do header |
|--------|-----------------|---------------|
| **Para fazer** | `open`, `under_review` | Amarelo/âmbar |
| **Fazendo** | `car_assigned`, `on_the_way`, `on_site`, `returning` | Azul |
| **Feito** | `completed`, `cancelled` | Verde (completed) / Cinza (cancelled) |

## Regras de negócio

- RN-20.1: Líder vê apenas suas próprias solicitações (filtro por `leader_user_id = auth.uid()`)
- RN-20.2: Cards ordenados por `created_at ASC` dentro de cada coluna (mais antigas no topo)
- RN-20.3: Ao mudar de status via Realtime, o card move de coluna automaticamente sem reload
- RN-20.4: Solicitações `cancelled` aparecem em "Feito" com badge "Cancelada" e opacidade reduzida
- RN-20.5: Clicar no card abre o detalhe da solicitação (painel lateral ou modal — igual ao fluxo existente)
- RN-20.6: Contador de cards no cabeçalho de cada coluna atualizado em tempo real
- RN-20.7: Colunas exibem estado vazio com mensagem contextual (ex: "Nenhuma solicitação pendente")
- RN-20.8: O outcome `found`/`not_found` (spec 022) exibido como badge no card quando preenchido

## Critérios de aceite

- [ ] Três colunas visíveis simultaneamente em tablet (768px) e desktop (1280px)
- [ ] Card exibe: prova, etapa, endereço resumido, status badge e outcome badge (se houver)
- [ ] Nova solicitação criada aparece em "Para fazer" em < 3 segundos sem reload
- [ ] Card move de coluna automaticamente ao mudar de status (ex: Mesa Central despacha → card vai para "Fazendo")
- [ ] Colunas com zero cards exibem placeholder vazio (sem erro visual)
- [ ] Clicar no card abre detalhe completo com comentários/chat (spec 021)

## Checklist técnico

### React

- [ ] Criar `web/src/features/requests/KanbanPage.tsx` com layout de três colunas (CSS Grid ou Flexbox)
- [ ] Criar `KanbanColumn.tsx` com header (label + contador) e lista de cards
- [ ] Criar `KanbanCard.tsx` com informações resumidas e badges de status e outcome
- [ ] Reutilizar `useRequests` existente — adicionar agrupamento por status no lado cliente
- [ ] Função utilitária `getColumn(status): 'todo' | 'doing' | 'done'` para mapear status → coluna
- [ ] Ao receber evento Realtime de atualização: mover card de coluna sem re-fetch
- [ ] Adicionar rota `/requests/kanban` (ou redirecionar `/requests` para o kanban se for substituição)
- [ ] Garantir que `StatusBadge` existente é reaproveitado nos cards
- [ ] Responsividade: em mobile (< 768px) exibir colunas como abas (Tab component) com scroll horizontal — ou decidir não suportar mobile para esta view

## Riscos

- Realtime move cards em tempo real, o que pode ser visualmente abrupto — considerar animação suave (CSS `transition`)
- Se o líder tiver muitas solicitações em "Feito", a coluna pode ficar longa — considerar collapsible ou scroll independente por coluna

## Observações para code review

- O agrupamento de status em colunas é lógica de apresentação — não mudar o banco
- Não duplicar a subscription Realtime; reutilizar o mesmo hook `useRequests` já existente
- `KanbanCard` não deve importar lógica de mutação — é puramente de leitura
