# 008 — Atribuição de Carro

## Contexto

Após visualizar as solicitações abertas e a posição dos carros no mapa, a Mesa Central precisa despachhar o carro mais adequado. Esse é o momento central da operação — deve ser rápido e sem ambiguidades.

## Objetivo

Fluxo de atribuição de carro a uma solicitação em no máximo 2 cliques, com transações seguras e atualização em tempo real para todas as partes.

## Problema

A atribuição é o gargalo operacional. Deve ser impossível atribuir o mesmo carro a duas missões simultâneas, e o motorista deve ser notificado imediatamente.

## Escopo

- Seleção de solicitação + seleção de carro → confirmação → atribuição
- Validação de que carro está disponível
- Atualização automática de status da solicitação para `car_assigned`
- Atualização automática de `Car.operational_status` para `on_mission`
- Registro em `request_history`
- Trigger de notificação ao motorista
- Reatribuição: trocar carro de uma missão já atribuída

## Fora do escopo

- Sugestão automática de carro mais próximo
- Atribuição em lote (múltiplas solicitações de uma vez)

## Regras de negócio

- RN-08.1: Apenas carros com `operational_status = 'available'` podem ser atribuídos
- RN-08.2: Uma solicitação só pode ter um carro atribuído por vez
- RN-08.3: Ao atribuir: `requests.status → car_assigned`, `cars.operational_status → on_mission`
- RN-08.4: Ambas as atualizações devem ocorrer atomicamente (ou as duas, ou nenhuma)
- RN-08.5: Motorista recebe notificação (via Realtime ou push) em < 5 segundos
- RN-08.6: Líder de Mesa recebe atualização de status em tempo real
- RN-08.7: Reatribuição: primeiro cancela status atual, depois atribui novo carro
- RN-08.8: Reatribuição libera o carro anterior (`available`) antes de colocar o novo em missão

## Critérios de aceite

- [ ] Botão "Atribuir" no card do carro (no painel ou via dropdown na solicitação)
- [ ] Modal de confirmação: "Atribuir Carro 03 para Prova X — Mesa 7?"
- [ ] Após confirmar: painel atualiza em tempo real (solicitação → car_assigned, carro → on_mission)
- [ ] Tentativa de atribuir carro em missão retorna erro claro "Carro indisponível"
- [ ] Motorista recebe atualização em tempo real no app mobile
- [ ] Líder vê badge mudar para "Carro Designado" em < 3 segundos
- [ ] Histórico da solicitação registra mudança de status com usuário e timestamp
- [ ] Botão "Reatribuir" disponível para solicitações com status `car_assigned`
- [ ] Reatribuição libera carro anterior antes de atribuir novo

## Checklist técnico

- [ ] Criar `web/src/features/assignment/useAssignCar.ts` com mutation de atribuição
- [ ] `assignCar(requestId, carId)`: transação que atualiza `requests` e `cars` atomicamente
- [ ] Implementar transação atômica via RPC Supabase: `CALL assign_car_to_request(request_id, car_id)`
- [ ] Criar stored procedure `assign_car_to_request` no banco que valida disponibilidade e atualiza ambas as tabelas
- [ ] Criar `AssignmentModal.tsx` com confirmação
- [ ] Adicionar `AssignCar` button no `CarCard` e `RequestDetailSidebar`
- [ ] Trigger ou Edge Function `on-request-assigned` para criar notificação no banco
- [ ] Criar stored procedure `reassign_car` para reatribuição
- [ ] Testar race condition: dois operadores tentam atribuir o mesmo carro simultaneamente

## Riscos

- Race condition: dois operadores da Mesa Central podem tentar atribuir o mesmo carro ao mesmo tempo → CRITICAL — deve ser resolvido via `SELECT FOR UPDATE` na stored procedure
- Atomicidade: se atualizar `requests` mas falhar em `cars`, estado fica inconsistente → usar RPC/transaction no Supabase

## Observações para code review

- A atribuição DEVE ser feita via stored procedure (RPC), não via dois UPDATEs sequenciais no cliente
- Stored procedure deve ter `BEGIN ... COMMIT` explícito com `RAISE EXCEPTION` se carro não disponível
- O cliente não deve assumir que a atribuição foi bem-sucedida antes de receber resposta da RPC

```sql
-- Exemplo da stored procedure
CREATE OR REPLACE FUNCTION assign_car_to_request(p_request_id UUID, p_car_id UUID)
RETURNS VOID AS $$
BEGIN
  -- Lock no carro para evitar race condition
  PERFORM id FROM cars WHERE id = p_car_id AND operational_status = 'available' FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Car is not available';
  END IF;
  
  UPDATE cars SET operational_status = 'on_mission', updated_at = now() WHERE id = p_car_id;
  UPDATE requests SET status = 'car_assigned', assigned_car_id = p_car_id, updated_at = now()
    WHERE id = p_request_id;
  
  INSERT INTO request_history (request_id, from_status, to_status, changed_by)
    SELECT p_request_id, status, 'car_assigned', auth.uid() FROM requests WHERE id = p_request_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
```
