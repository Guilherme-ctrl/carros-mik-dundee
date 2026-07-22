# Tasks — 004 Gestão de Líderes

- [ ] **T04.1** Criar `supabase/migrations/002_create_leaders.sql` com tabela + RLS conforme database.md
- [ ] **T04.2** Criar `web/src/features/leaders/LeadersPage.tsx` com tabela de líderes (nome, mesa, telefone, status, ações)
- [ ] **T04.3** Criar `web/src/features/leaders/useLeaders.ts` com `getLeaders`, `createLeader`, `updateLeader`, `toggleActive`
- [ ] **T04.4** Criar `LeaderFormModal.tsx` (compartilhado para criar e editar) com validação de campos obrigatórios
- [ ] **T04.5** Implementar `StatusBadge` component com cores para ativo/inativo
- [ ] **T04.6** Adicionar confirmação antes de inativar líder
- [ ] **T04.7** Exportar `useLeaders({ activeOnly: true })` como hook para o dropdown de solicitações
- [ ] **T04.8** Adicionar rota `/admin/leaders` protegida para central
- [ ] **T04.9** Testar que líderes inativos não aparecem no dropdown de criação de solicitação
