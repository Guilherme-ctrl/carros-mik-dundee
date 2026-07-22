# 024 — Realtime Automático no Painel de Carros

## Contexto

O spec 007 previa `useRealtime('cars', handler)` no dashboard do operador. Na prática, o `CarsPanel` não tem subscription ativa na tabela `cars`. Quando um carro é atribuído a uma solicitação, `cars.operational_status` muda para `on_mission` no banco, mas o painel só reflete isso após reload da página.

## Objetivo

Adicionar subscription Supabase Realtime na tabela `cars` dentro do hook `useCars()` para que o painel de carros do operador atualize automaticamente sem intervenção do usuário.

## Problema

O operador precisa dar refresh manual para ver o status atual dos carros. Em um evento ao vivo com múltiplas atribuições simultâneas, isso gera confusão operacional — o operador pode tentar atribuir um carro que já está `on_mission`.

## Escopo

- Subscription Realtime em `cars` dentro de `useCars()` (ou hook equivalente)
- Atualizações refletidas no `CarsPanel` do dashboard do operador sem reload
- Cobre mudanças de `operational_status`: `available → on_mission → available`

## Fora do escopo

- Atualização de posição GPS dos carros (coberto pela spec 011)
- Outros painéis além do `CarsPanel` do operador
- Notificação sonora ao mudar status do carro

## Regras de negócio

- RN-24.1: Qualquer mudança em `cars` (INSERT, UPDATE) deve refletir no painel em < 3 segundos
- RN-24.2: A subscription deve ser cancelada (`unsubscribe`) ao desmontar o hook para evitar memory leak
- RN-24.3: Ao receber evento Realtime, atualizar o item afetado no estado local sem refetch completo da lista

## Critérios de aceite

- [ ] Atribuir carro a uma solicitação → painel de carros muda de `available` para `on_mission` automaticamente
- [ ] Concluir/cancelar missão → carro volta para `available` no painel sem reload
- [ ] Nenhum crash ou subscription duplicada ao navegar para fora e voltar ao dashboard
- [ ] Atualização visível em < 3 segundos após a mudança no banco

## Checklist técnico

### React

- [ ] Em `useCars()` (ou `CarsPanel.tsx`), adicionar `supabase.channel('cars-realtime').on('postgres_changes', { event: '*', schema: 'public', table: 'cars' }, handler).subscribe()`
- [ ] No handler: receber o payload do evento e atualizar o estado local:
  - `UPDATE`: substituir o item com `id === payload.new.id` na lista
  - `INSERT`: adicionar o novo carro à lista
- [ ] Retornar `() => supabase.removeChannel(channel)` no `useEffect` cleanup
- [ ] Garantir que a subscription não é criada múltiplas vezes (checar dependências do `useEffect`)

## Riscos

- Se a tabela `cars` tiver RLS restritiva para `SELECT`, o Realtime pode não enviar eventos — verificar que a policy de Realtime permite leitura para o role `central_operator`
- Subscription duplicada ao usar `React.StrictMode` (double-mount) — garantir cleanup correto

## Observações para code review

- Preferir atualização cirúrgica (`map` no array existente) a refetch completo — evita flash de loading
- O canal deve ter nome único (`cars-realtime`) para evitar conflito com outros canais ativos no dashboard
