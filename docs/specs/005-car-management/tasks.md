# Tasks — 005 Gestão de Carros

- [ ] **T05.1** Criar `supabase/migrations/003_create_cars.sql` com enum `car_operational_status`, tabela, RLS e trigger de `updated_at`
- [ ] **T05.2** Criar view ou Edge Function para buscar usuários com role `driver` (para dropdown)
- [ ] **T05.3** Criar `web/src/features/cars/CarsPage.tsx` com grade/tabela de carros
- [ ] **T05.4** Criar `web/src/features/cars/useCars.ts` com `getCars`, `createCar`, `updateCar`, `updateStatus`
- [ ] **T05.5** Criar `CarFormModal.tsx` com todos os campos (número, piloto, copiloto, telefones, driver_user_id)
- [ ] **T05.6** Criar `CarStatusBadge.tsx` com cores por status conforme ui-ux.md
- [ ] **T05.7** Implementar `StatusSelector` dropdown inline para mudança manual de status
- [ ] **T05.8** Adicionar Realtime subscription em `cars` via `useRealtime` no `CarsPage`
- [ ] **T05.9** Adicionar rota `/admin/cars` ao router protegida para central
- [ ] **T05.10** Criar `supabase/functions/update-car-status/index.ts` chamado ao concluir/cancelar missão
- [ ] **T05.11** Testar: atribuir missão → carro muda para `on_mission` automaticamente
- [ ] **T05.12** Testar: concluir missão → carro muda para `available` automaticamente
