# Tasks — 020 Kanban do Líder de Mesa

## React

- [ ] **T20.1** Criar função utilitária `getKanbanColumn(status: RequestStatus): 'todo' | 'doing' | 'done'` com o mapeamento definido no spec
- [ ] **T20.2** Criar `web/src/features/requests/KanbanPage.tsx` com layout de três colunas usando CSS Grid
- [ ] **T20.3** Criar `web/src/features/requests/components/KanbanColumn.tsx` com header (label + contador de cards) e lista scrollável
- [ ] **T20.4** Criar `web/src/features/requests/components/KanbanCard.tsx` exibindo: prova, etapa, endereço resumido, `StatusBadge` e badge de outcome (quando preenchido)
- [ ] **T20.5** Em `KanbanPage`, usar `useRequests` existente e derivar três arrays (`todo`, `doing`, `done`) com `useMemo` + `getKanbanColumn`
- [ ] **T20.6** Garantir que o evento Realtime de mudança de status re-agrupa os cards sem re-fetch (derivação reativa)
- [ ] **T20.7** Adicionar placeholder vazio em cada `KanbanColumn` quando a lista está vazia
- [ ] **T20.8** Ao clicar no `KanbanCard`, abrir detalhe da solicitação (reusar `RequestDetailSidebar` ou modal existente)
- [ ] **T20.9** Adicionar rota `/requests/kanban` no router e link de navegação na view do líder
- [ ] **T20.10** Adicionar transição CSS suave nos cards para mudança de coluna (ou simplesmente re-render imediato — decidir conforme teste)
- [ ] **T20.11** Testar responsividade em 768px (tablet): três colunas lado a lado sem overflow

## Testes manuais

- [ ] **T20.12** Criar solicitação → aparece em "Para fazer" em < 3 s sem reload
- [ ] **T20.13** Mesa Central despacha carro → card move para "Fazendo" em < 3 s
- [ ] **T20.14** Motorista conclui missão → card move para "Feito" em < 3 s
- [ ] **T20.15** Cancelar solicitação → card em "Feito" com badge "Cancelada" e visual diferenciado
