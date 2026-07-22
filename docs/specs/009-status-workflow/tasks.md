# Tasks — 009 Fluxo de Status

- [x] **T09.1** Criar função `is_valid_transition(from, to)` SQL com matriz de transições válidas
- [x] **T09.2** Criar stored procedure `update_request_status(request_id, new_status, notes?)` com validação
- [x] **T09.3** Dentro da procedure: registrar em `request_history` e atualizar `cars.operational_status` se estado final
- [x] **T09.4** Adicionar à migration `007_create_status_procedures.sql`
- [x] **T09.5** Criar `web/src/features/requests/useUpdateStatus.ts` chamando `supabase.rpc('update_request_status')`
- [x] **T09.6** Criar `StatusTransitionButtons.tsx` que exibe botões de próximos estados possíveis a partir do atual
- [x] **T09.7** Criar `web/src/features/requests/RequestTimeline.tsx` com histórico cronológico
- [x] **T09.8** Buscar `request_history` com join para nome do usuário (via `profiles` view ou desnormalizado)
- [x] **T09.9** Adicionar subscription Realtime em `request_history` na `RequestDetailSidebar`
- [ ] **T09.10** Testar transição inválida: tentar ir de `completed` para qualquer status → erro
- [ ] **T09.11** Testar carro liberado: concluir missão → `cars.operational_status = available`
- [ ] **T09.12** Verificar que timeline exibe horários em GMT-3
