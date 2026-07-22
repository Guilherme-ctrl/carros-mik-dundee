# 023 — Drawer de Solicitações do Operador

## Contexto

O dashboard do operador (Mesa Central) tem três painéis lado a lado: solicitações (esquerda), missões ativas / carros (centro) e mapa (direita). Durante momentos de alta atividade, o operador pode querer focar no mapa — ver onde estão todos os carros — sem a coluna de solicitações ocupando um terço da tela.

## Objetivo

Adicionar um botão de minimizar/restaurar no painel de solicitações. Quando minimizado, o painel some e o mapa expande para ocupar o espaço liberado.

## Problema

Sem essa opção, o operador não tem como ganhar área de mapa sem sair do dashboard. Em situações de múltiplos carros em movimento simultâneo, mais área de mapa equivale a mais controle operacional.

## Escopo

- Botão de toggle (minimizar/restaurar) no cabeçalho do painel de solicitações
- Quando minimizado: painel de solicitações oculto; mapa expande para preencher o espaço
- Painel de missões ativas/carros permanece visível e inalterado
- Transição CSS suave (slide)
- Estado persistido apenas na sessão (useState — sem localStorage nem banco)

## Fora do escopo

- Minimizar o painel de missões ativas ou o mapa
- Persistência do estado entre reloads
- Drawer inferior (bottom sheet)
- Versão mobile (drawer é exclusivo do dashboard web do operador)

## Layout

### Painel expandido (estado padrão)

```
┌──────────────┬──────────────┬──────────────────────┐
│  Solicitações│ Missões/Carros│       Mapa           │
│    [←]       │              │                      │
└──────────────┴──────────────┴──────────────────────┘
```

### Painel minimizado

```
┌──────────────┬────────────────────────────────────┐
│ Missões/Carros│           Mapa                    │
│              │                                    │
└──────────────┴────────────────────────────────────┘
```

> O painel de solicitações some completamente (`display: none` ou `width: 0` com overflow hidden). O botão de restaurar pode aparecer como um ícone fixo na borda esquerda da tela.

## Regras de negócio

- RN-23.1: Estado inicial é expandido (painel visível)
- RN-23.2: Botão de minimizar fica no cabeçalho do painel de solicitações, lado direito, com ícone de chevron/seta
- RN-23.3: Quando minimizado, um botão flutuante ou aba na borda esquerda permite restaurar o painel sem precisar rolar
- RN-23.4: A transição de largura usa `transition: width 250ms ease-in-out` para evitar salto brusco
- RN-23.5: O estado é local (useState) — reload da página restaura o padrão expandido
- RN-23.6: O painel de missões ativas não muda de tamanho nem de posição ao minimizar/restaurar

## Critérios de aceite

- [ ] Botão de toggle visível no cabeçalho do painel de solicitações
- [ ] Clicar no botão: painel de solicitações some com animação suave; mapa expande
- [ ] Quando minimizado: botão ou tab na borda esquerda permite restaurar
- [ ] Clicar em restaurar: painel volta com animação suave
- [ ] Painel de missões/carros não sofre alteração visual ao minimizar/restaurar
- [ ] Nenhuma quebra de layout em 1280px e 1440px de largura
- [ ] Realtime continua funcionando (solicitações continuam sendo recebidas mesmo com painel oculto)

## Checklist técnico

### React

- [ ] Adicionar `const [requestsPanelOpen, setRequestsPanelOpen] = useState(true)` em `DashboardPage.tsx`
- [ ] Passar `requestsPanelOpen` e `onToggle` como props para `RequestsPanel.tsx`
- [ ] No `RequestsPanel`: aplicar `transition-[width] duration-250 ease-in-out` e `overflow-hidden`; usar `w-full` quando aberto e `w-0` quando fechado
- [ ] Adicionar botão de toggle no cabeçalho do `RequestsPanel` com ícone `ChevronLeft`/`ChevronRight` (ou equivalente do design system)
- [ ] Quando `requestsPanelOpen === false`, exibir tab/botão flutuante na borda esquerda do dashboard com ícone de restaurar e contador de solicitações abertas
- [ ] No `DashboardPage`, ajustar o `grid-template-columns` reativamente: `requestsPanelOpen ? 'auto 1fr 2fr' : '1fr 2fr'`
- [ ] Garantir que o hook `useRequests` (dentro de `RequestsPanel`) **não é desmontado** ao minimizar — usar `visibility: hidden` / `display: hidden` no wrapper, não condicional de renderização, para manter a subscription Realtime ativa

## Riscos

- Se o `RequestsPanel` for desmontado ao minimizar (`{requestsPanelOpen && <RequestsPanel />}`), a subscription Realtime é destruída e novas solicitações não aparecem até restaurar — garantir renderização condicional por CSS, não por React conditional render
- Transição de largura com `width: 0` pode colapsar elementos internos de forma inesperada — testar com `min-width: 0` nos elementos filhos

## Observações para code review

- O estado do drawer é preocupação de layout (`DashboardPage`) — não vazar para o `RequestsPanel` além das props `isOpen` e `onToggle`
- O contador de solicitações abertas no botão de restaurar deve vir do mesmo dado já carregado, sem nova query
