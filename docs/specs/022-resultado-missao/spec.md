# 022 — Resultado de Missão (Achei / Não Achei)

## Contexto

Após chegar ao local, o motorista pode ou não encontrar o que foi buscar — um objeto, uma pessoa, uma confirmação visual. Hoje o sistema não registra esse resultado: a missão vai direto para `completed` sem informar se o objetivo foi cumprido. O líder fica sem saber se a prova foi resolvida ou se precisa tentar de outro jeito.

## Objetivo

Permitir que o motorista registre o resultado da missão com dois botões simples: **"Achei"** e **"Não achei"**. O resultado fica visível para todos os atores e direciona o fluxo de encerramento.

## Problema

Sem o resultado, o líder precisa ligar ou mandar mensagem para saber se o objetivo foi cumprido. Isso gera o mesmo problema que o sistema tenta resolver: comunicação fora do canal oficial.

## Escopo

- Novo campo `outcome` (enum nullable) na tabela `requests`
- Botões "Achei" e "Não achei" na tela de detalhe de missão do motorista (Flutter)
- "Achei" → define `outcome = found` e transiciona status para `completed`
- "Não achei" → define `outcome = not_found`, mantém status atual; motorista pode mudar para "Achei" depois
- Badge de outcome visível para todos os atores: líder (kanban + detalhe), operador (sidebar), motorista (detalhe)
- Notificação in-app ao líder quando outcome é definido ou alterado

## Fora do escopo

- Campo obrigatório de justificativa ao marcar "Não achei"
- Atribuição automática de outro carro ao "Não achei"
- Outcome acessível por Mesa Central para alterar (apenas o motorista do carro atribuído pode definir)
- Analytics por prova ou taxa de sucesso

## Regras de negócio

- RN-22.1: Apenas o motorista do carro atribuído (`car.driver_user_id = auth.uid()`) pode definir o outcome
- RN-22.2: Outcome pode ser definido a qualquer momento enquanto a missão estiver ativa (status diferente de `completed` ou `cancelled`)
- RN-22.3: Clicar "Achei" → `UPDATE requests SET outcome = 'found', status = 'completed'` em transação única
- RN-22.4: Clicar "Não achei" → `UPDATE requests SET outcome = 'not_found'` sem mudar status
- RN-22.5: Se outcome já for `not_found`, o botão "Achei" ainda aparece e pode ser acionado — substitui o outcome
- RN-22.6: Após `outcome = found` / status `completed`, os botões somem (missão encerrada)
- RN-22.7: Ao definir outcome, criar notificação in-app para `leader_user_id` (tipo `outcome_set`)
- RN-22.8: Outcome exibido como badge no card do kanban (spec 020) e na sidebar do operador

## Valores do enum

| Valor | Exibição | Cor |
|-------|----------|-----|
| `found` | ✓ Achei | Verde |
| `not_found` | ✗ Não achei | Vermelho/âmbar |
| `null` | (sem badge) | — |

## Critérios de aceite

- [ ] Botões "Achei" e "Não achei" visíveis na tela de detalhe de missão do motorista (status ativo)
- [ ] Clicar "Achei" encerra a missão (status → `completed`) e exibe badge verde "Achei" para todos
- [ ] Clicar "Não achei" exibe badge âmbar "Não achei" mas missão continua ativa
- [ ] Motorista que clicou "Não achei" ainda pode clicar "Achei" para encerrar
- [ ] Botões desaparecem após missão `completed` ou `cancelled`
- [ ] Líder recebe notificação in-app ao motorista definir outcome
- [ ] Badge de outcome visível no kanban do líder (spec 020) e na sidebar do operador
- [ ] Mudança de outcome aparece em todos os atores em < 3 segundos via Realtime

## Checklist técnico

### Supabase

- [ ] Criar migration `XXX_add_outcome_to_requests.sql`:
  - `CREATE TYPE request_outcome AS ENUM ('found', 'not_found');`
  - `ALTER TABLE requests ADD COLUMN outcome request_outcome;`
- [ ] Atualizar RLS de `requests`: motorista só pode fazer `UPDATE` no campo `outcome` da missão atribuída ao próprio carro
- [ ] Criar `supabase/functions/on-outcome-set/index.ts`: ao UPDATE de `outcome`, criar notificação `outcome_set` para `leader_user_id` da solicitação
- [ ] Configurar Database Webhook para disparar `on-outcome-set` quando `outcome` mudar em `requests`

### Flutter

- [ ] Adicionar `outcome` à entidade `Mission` (domain)
- [ ] Criar use case `SetOutcome(requestId, outcome)` em `features/missions/domain/`
- [ ] Adicionar botões "Achei" e "Não achei" na `MissionDetailPage`:
  - Visíveis apenas se `status != completed && status != cancelled`
  - "Achei" chama `SetOutcome(found)` e dispara transição para `completed`
  - "Não achei" chama `SetOutcome(not_found)` sem mudar status
  - Após `outcome = found`, substituir botões por badge de conclusão
- [ ] Exibir badge de outcome (`found` ou `not_found`) no cabeçalho da `MissionDetailPage`

### React

- [ ] Adicionar `outcome` ao tipo `Request` no frontend
- [ ] Exibir badge de outcome na `RequestDetailSidebar` (operador) — sem botões de ação (somente leitura na web)
- [ ] Exibir badge de outcome no `KanbanCard` (spec 020) — somente leitura
- [ ] Badge de outcome reativo via Realtime (canal `requests` já existente)

## Riscos

- A transação `outcome = found` + `status = completed` deve ser atômica — se executada em dois UPDATEs separados, há janela onde status muda mas outcome não está salvo
- RLS de update por campo individual (apenas `outcome`) pode ser complexo — alternativa: edge function para garantir autorização

## Observações para code review

- Preferir uma Edge Function para a ação "Achei" para garantir atomicidade e validação server-side de autorização
- O Realtime de `requests` já emite eventos de UPDATE — o badge vai atualizar automaticamente sem nova subscription
