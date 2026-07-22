# Tasks — 022 Resultado de Missão (Achei / Não Achei)

## Supabase

- [ ] **T22.1** Criar migration `XXX_add_outcome_to_requests.sql`:
  - `CREATE TYPE request_outcome AS ENUM ('found', 'not_found');`
  - `ALTER TABLE requests ADD COLUMN outcome request_outcome;`
- [ ] **T22.2** Atualizar política RLS de UPDATE em `requests`: motorista autenticado pode atualizar `outcome` apenas nas solicitações onde `assigned_car_id` aponta para um carro com `driver_user_id = auth.uid()`
- [ ] **T22.3** Criar `supabase/functions/on-outcome-set/index.ts`:
  - Receber webhook de UPDATE em `requests` quando `outcome` muda
  - Buscar `leader_user_id` da solicitação
  - Inserir notificação `outcome_set` na tabela `notifications` para o líder
- [ ] **T22.4** Criar Edge Function `set-mission-outcome` para ação "Achei" (atualiza `outcome = found` + `status = completed` atomicamente):
  - Validar que o chamador é o `driver_user_id` do carro atribuído
  - Executar UPDATE em uma única chamada SQL
  - Inserir entrada em `request_history`
- [ ] **T22.5** Configurar Database Webhook para `on-outcome-set` disparar em UPDATE de `outcome` em `requests`
- [ ] **T22.6** Testar Edge Functions localmente com `supabase functions serve`

## Flutter

- [ ] **T22.7** Adicionar campo `outcome: RequestOutcome?` à entidade `Mission` e ao mapeamento do repositório
- [ ] **T22.8** Criar enum `RequestOutcome { found, notFound }` no domain
- [ ] **T22.9** Criar use case `SetOutcomeNotFound(requestId)` que faz UPDATE de `outcome = not_found` diretamente (sem mudar status)
- [ ] **T22.10** Criar use case `SetOutcomeFound(requestId)` que chama a Edge Function `set-mission-outcome`
- [ ] **T22.11** Adicionar botões "Achei" (verde) e "Não achei" (âmbar) na `MissionDetailPage`:
  - Renderizados apenas quando `status != completed && status != cancelled`
  - "Achei" → chamar `SetOutcomeFound`; ao completar, navegar de volta ou exibir estado de conclusão
  - "Não achei" → chamar `SetOutcomeNotFound`; manter na tela com badge atualizado
- [ ] **T22.12** Exibir badge de outcome no cabeçalho da `MissionDetailPage` quando `outcome != null`
- [ ] **T22.13** Após `outcome = found` (missão `completed`): substituir botões por mensagem de conclusão

## React

- [ ] **T22.14** Adicionar `outcome: 'found' | 'not_found' | null` ao tipo `Request` no TypeScript
- [ ] **T22.15** Criar `OutcomeBadge.tsx` component com ícone + label + cor conforme valor do enum
- [ ] **T22.16** Adicionar `OutcomeBadge` na `RequestDetailSidebar` (operador) — leitura apenas, sem botões
- [ ] **T22.17** Adicionar `OutcomeBadge` no `KanbanCard` (spec 020) quando `outcome != null`
- [ ] **T22.18** Garantir que badge atualiza em tempo real via Realtime (canal `requests` já emite eventos de UPDATE)

## Testes manuais

- [ ] **T22.19** Motorista clica "Não achei" → badge âmbar aparece para líder em < 3 s; status não muda
- [ ] **T22.20** Motorista clica "Achei" após "Não achei" → badge muda para verde; missão vai para `completed`; botões desaparecem
- [ ] **T22.21** Motorista clica "Achei" diretamente → missão `completed`; badge verde para todos
- [ ] **T22.22** Líder recebe notificação in-app ao motorista definir outcome
- [ ] **T22.23** Outro motorista não vê os botões de outcome na missão de um carro que não é o seu
