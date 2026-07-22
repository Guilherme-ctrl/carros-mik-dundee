# 009 — Fluxo de Status da Missão

## Contexto

Após a atribuição, a missão passa por uma sequência de estados que refletem o progresso real do carro. A Mesa Central e o Líder de Mesa precisam acompanhar esse progresso em tempo real.

## Objetivo

Implementar o fluxo completo de estados de missão com validação de transições, registro de histórico e atualização em tempo real.

## Problema

Sem controle de estados, não há como saber se o carro chegou ao destino, se a missão foi concluída ou se o motorista está retornando.

## Escopo

- Transições de status conforme regras definidas em domain.md
- Registro automático em `request_history` a cada transição
- Atualização de `Car.operational_status` ao concluir/cancelar
- Timeline de histórico no detalhe da solicitação
- Validação de transições no servidor (não apenas no cliente)

## Fora do escopo

- Mudança de status pelo app mobile (story 010)
- Cancelamento pelo líder (coberto na story 006)

## Regras de negócio

Ver tabela completa em product/flows.md — seção "Regras de transição".

Resumo das críticas:
- RN-09.1: Apenas transições válidas são aceitas — servidor rejeita inválidas
- RN-09.2: `completed` e `cancelled` são estados finais — sem mudança depois
- RN-09.3: Ao chegar em `completed` ou `cancelled`: `Car.operational_status → available`
- RN-09.4: Toda transição registra em `request_history` com `changed_by` e `changed_at`
- RN-09.5: Mesa Central pode mudar para qualquer estado (exceto após final)
- RN-09.6: Motorista só pode avançar no fluxo (não pode voltar)

## Critérios de aceite

- [ ] Mesa Central pode mover manualmente qualquer solicitação entre estados (exceto finais)
- [ ] Timeline de histórico exibe todas as mudanças com autor, horário e status anterior/novo
- [ ] Ao concluir, carro volta para `available` automaticamente
- [ ] Ao cancelar, carro volta para `available` automaticamente (se estava em missão)
- [ ] Tentativa de transição inválida retorna erro claro
- [ ] Histórico exibido em ordem cronológica no detalhe da solicitação
- [ ] Mesa Central vê mudanças de status do motorista em tempo real

## Checklist técnico

- [ ] Criar stored procedure `update_request_status(request_id, new_status)` com validação de transição
- [ ] A procedure valida: quem pode mudar para qual status, e se a transição é válida
- [ ] Ao mudar para `completed` ou `cancelled`: `UPDATE cars SET operational_status = 'available'`
- [ ] Criar `web/src/features/requests/useUpdateStatus.ts`
- [ ] `StatusTransitionButtons` na `RequestDetailSidebar` — botões conforme estado atual
- [ ] Criar `web/src/features/requests/RequestTimeline.tsx` exibindo `request_history`
- [ ] Subscription Realtime em `request_history` para atualizar timeline ao vivo
- [ ] Adicionar `supabase/migrations/007_create_status_procedures.sql`

## Riscos

- Validação apenas no cliente pode ser bypassada — transições DEVEM ser validadas no banco
- Se carro concluir missão mas `cars.operational_status` não atualizar → carro fica preso como `on_mission`

## Observações para code review

```sql
-- Matriz de transições válidas
CREATE OR REPLACE FUNCTION is_valid_transition(from_s request_status, to_s request_status)
RETURNS BOOLEAN AS $$
  SELECT (from_s, to_s) IN (
    ('open', 'under_review'), ('open', 'car_assigned'), ('open', 'cancelled'),
    ('under_review', 'car_assigned'), ('under_review', 'cancelled'),
    ('car_assigned', 'on_the_way'), ('car_assigned', 'cancelled'),
    ('on_the_way', 'on_site'),
    ('on_site', 'returning'), ('on_site', 'completed'),
    ('returning', 'completed')
  );
$$ LANGUAGE SQL IMMUTABLE;
```
