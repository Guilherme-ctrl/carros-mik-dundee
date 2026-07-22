# Tasks — 024 Realtime Automático no Painel de Carros

## React

- [ ] **T24.1** Localizar `useCars()` (ou onde a lista de carros é buscada no `CarsPanel`) e adicionar subscription Realtime:
  ```ts
  const channel = supabase
    .channel('cars-realtime')
    .on('postgres_changes', { event: '*', schema: 'public', table: 'cars' }, (payload) => {
      if (payload.eventType === 'UPDATE') {
        setCars(prev => prev.map(c => c.id === payload.new.id ? { ...c, ...payload.new } : c))
      }
      if (payload.eventType === 'INSERT') {
        setCars(prev => [...prev, payload.new as Car])
      }
    })
    .subscribe()
  return () => { supabase.removeChannel(channel) }
  ```
- [ ] **T24.2** Verificar que o `useEffect` de subscription tem array de dependências vazio `[]` — não recriar ao rerender
- [ ] **T24.3** Checar no Supabase Dashboard que a tabela `cars` tem Realtime habilitado (Publication `supabase_realtime` inclui `cars`)

## Testes manuais

- [ ] **T24.4** Abrir dashboard do operador → atribuir carro em outra aba → verificar que o card do carro muda de status sem reload
- [ ] **T24.5** Completar/cancelar missão → verificar que carro volta para `available` no painel automaticamente
- [ ] **T24.6** Navegar para fora do dashboard e voltar → não deve haver erro de channel duplicado no console
