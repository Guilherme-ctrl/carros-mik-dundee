# Tasks — 008 Atribuição de Carro

- [ ] **T08.1** Criar stored procedure `assign_car_to_request(request_id, car_id)` com SELECT FOR UPDATE e transação atômica
- [ ] **T08.2** Criar stored procedure `reassign_car(request_id, new_car_id)` para reatribuição
- [ ] **T08.3** Adicionar stored procedures à migration `006_create_procedures.sql`
- [ ] **T08.4** Criar `web/src/features/assignment/useAssignCar.ts` com `assignCar` e `reassignCar` via `supabase.rpc()`
- [ ] **T08.5** Criar `AssignmentModal.tsx` com confirmação mostrando carro e solicitação selecionados
- [ ] **T08.6** Adicionar botão "Atribuir" no `CarCard` que abre `AssignmentModal` com a solicitação selecionada
- [ ] **T08.7** Adicionar botão "Atribuir Carro" na `RequestDetailSidebar` com dropdown de carros disponíveis
- [ ] **T08.8** Adicionar botão "Reatribuir" na sidebar quando status é `car_assigned`
- [ ] **T08.9** Criar Edge Function `on-request-assigned` que cria notificação para o motorista ao mudar para `car_assigned`
- [ ] **T08.10** Testar erro quando carro não disponível: exibir toast "Carro indisponível — escolha outro"
- [ ] **T08.11** Testar race condition: simular dois requests simultâneos para o mesmo carro
- [ ] **T08.12** Verificar que histórico é registrado corretamente na `request_history`
