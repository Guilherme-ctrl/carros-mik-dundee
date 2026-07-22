# Tasks — 006 Abertura de Solicitação

- [ ] **T06.1** Criar `supabase/migrations/004_create_requests.sql` com tabela, enum, RLS, indexes
- [ ] **T06.2** Criar `supabase/migrations/005_create_request_history.sql` com tabela e RLS
- [ ] **T06.3** Criar trigger `after_request_insert` que insere em `request_history` com `to_status = 'open'` (SECURITY DEFINER)
- [ ] **T06.4** Criar `web/src/features/requests/NewRequestPage.tsx` com formulário completo
- [ ] **T06.5** Implementar validação de campos obrigatórios com feedback visual inline
- [ ] **T06.6** Conectar dropdown de líderes ao `useLeaders({ activeOnly: true })`
- [ ] **T06.7** Criar `web/src/features/requests/useRequests.ts` com `getMyRequests`, `createRequest`, `cancelRequest`
- [ ] **T06.8** `createRequest` preenche automaticamente `leader_user_id = auth.uid()` e `status = 'open'`
- [ ] **T06.9** Criar `web/src/features/requests/RequestsListPage.tsx` com cards/tabela de solicitações
- [ ] **T06.10** Implementar `StatusBadge` com cores por status (reutilizável em todo o sistema)
- [ ] **T06.11** Exibir `created_at` formatado em GMT-3 usando `date-fns/ptBR`
- [ ] **T06.12** Botão "Cancelar" visível apenas para status `open` e `under_review`, com modal de confirmação
- [ ] **T06.13** Adicionar subscription Realtime em `requests` para atualizar lista do líder
- [ ] **T06.14** Testar fluxo completo: abrir solicitação como líder → aparece no dashboard da Mesa Central
