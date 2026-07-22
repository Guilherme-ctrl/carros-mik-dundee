# Tasks — 023 Drawer de Solicitações do Operador

## React

- [x] **T23.1** Adicionar `const [requestsPanelOpen, setRequestsPanelOpen] = useState(true)` em `DashboardPage.tsx`
- [x] **T23.2** Ajustar `grid-template-columns` do layout de `DashboardPage` reativamente:
  - Aberto: `'[requests] 24rem [missions] 1fr [map] 2fr'`
  - Fechado: `'[requests] 0px [missions] 1fr [map] 2fr'`
  - `transition: 'grid-template-columns 250ms ease-in-out'` via `style` inline
- [x] **T23.3** No `RequestsPanel.tsx`:
  - Adicionar prop `isOpen?: boolean` e `onToggle?: () => void`
  - Container usa `min-w-0 overflow-hidden` — o grid column controla a largura
  - `fullWidth` continua funcionando para mobile
- [x] **T23.4** Adicionar botão de toggle no cabeçalho do `RequestsPanel`:
  - Ícone ChevronLeft (SVG inline) quando aberto, ChevronRight quando fechado
  - `onClick={onToggle}`
  - Posicionado na extremidade direita do header, ao lado do badge de contagem
- [x] **T23.5** Quando `!requestsPanelOpen`, exibir botão flutuante na borda esquerda do dashboard:
  - `fixed left-0 top-1/2 -translate-y-1/2` via Tailwind
  - Ícone ChevronRight + contador de solicitações abertas
  - `onClick={() => setRequestsPanelOpen(true)}`; `hidden lg:flex` (desktop only)
- [x] **T23.6** Garantir que `RequestsPanel` **nunca é desmontado** (apenas oculto por CSS) para manter subscription Realtime ativa — verificar que não há `{requestsPanelOpen && <RequestsPanel />}` no código

## Testes manuais

- [ ] **T23.7** Clicar minimizar → painel some com animação suave; mapa expande; missões/carros inalterados
- [ ] **T23.8** Com painel minimizado, criar nova solicitação em outra aba → restaurar painel → nova solicitação aparece (Realtime ativo)
- [ ] **T23.9** Clicar botão flutuante de restaurar → painel volta com animação
- [ ] **T23.10** Testar layout em 1280px e 1440px de largura sem quebra
