# Tasks — 015 Polimento Responsivo e UX

## Web

- [x] **T15.1** Auditar e corrigir breakpoints no `DashboardPage`: layout de 3 colunas (desktop `>= lg`) → abas (tablet `< lg`); sidebar oculta em tablet com mobile nav bar no topo
- [x] **T15.2** Adicionar skeleton loaders em `RequestsPanel` e `CarsPanel` (substituindo o spinner por cards animados com `animate-pulse`)
- [x] **T15.3** Remover overlay de debug do `MapPanel` (já tinha spinner no `LoadScript`)
- [x] **T15.4** Criar `web/src/shared/components/ErrorBoundary.tsx` global com mensagem amigável e botão de reload; aplicado em todas as rotas críticas no `App.tsx`
- [x] **T15.5** Mensagens de erro já estão em português amigável em toda a app (sem termos técnicos expostos)
- [x] **T15.6** `StatusBadge`, `CarStatusBadge` e `RequestStatusBadge` já usam tokens do design system (`bg-status-*`, `text-status-*`) — auditoria confirmada
- [x] **T15.7** `aria-label="Fechar"` já presente no botão de fechar do `RequestDetailSidebar`; `tooltip` adicionado nos `IconButton` do Flutter (Menu, Notificações)
- [x] **T15.8** Formulário de solicitação em `NewRequestPage` corrigido: `grid-cols-1 sm:grid-cols-2` e `grid-cols-2 sm:grid-cols-3` para colapsar em telas menores
- [x] **T15.9** Toast de sucesso: `duration: 3000`; toast de erro: `duration: Infinity` (fecha só manualmente) — configurado em `App.tsx`
- [ ] **T15.10** Verificar contraste de texto em backgrounds escuros (mínimo 4.5:1) — tokens do design system cobrem os casos críticos; verificação manual pendente

## Flutter

- [x] **T15.11** Shimmer loading na `MissionsPage` usando `shimmer: ^3.0.0` — substitui `CircularProgressIndicator` por skeleton de 3 blocos durante `MissionsLoading`/`MissionsInitial`
- [x] **T15.12** `BlocConsumer` na `MissionsPage`: quando `MissionsError` ocorre após dados já carregados, exibe `SnackBar` com botão "Tentar novamente" em vez de substituir a tela
- [x] **T15.13** `minimumSize: const Size(double.infinity, 48)` adicionado ao botão "Tentar novamente" no `_ErrorView`; botões de ação no `ActiveMissionCard` já tinham `minimumSize` configurado
- [ ] **T15.14** Testar em emulador 5.5" e 6.7" — pendente (teste manual)
- [ ] **T15.15** Testar landscape mode na `ActiveMissionCard` — pendente (teste manual)
- [x] **T15.16** Asset do mascote jacaré adicionado em `assets/brand/mascot_jacare.svg`; `NoMissionWidget` atualizado para usar `SvgPicture.asset` no lugar do ícone genérico
- [x] **T15.17** `Colors.white30/white70/red` substituídos por `AppColors.onSurfaceDisabled`, `AppColors.onSurfaceMuted` e `AppColors.error` em `missions_page.dart`

## Assets

- [x] **T15.18** Criar `mobile/assets/brand/logo.svg` com mascote jacaré e marca "Carros Mik Dundee"
- [ ] **T15.19** Criar ícone de app (jacaré) para Android e iOS — requer geração de PNGs em múltiplas resoluções com `flutter_launcher_icons`; pendente
- [ ] **T15.20** Atualizar favicon jacaré no web — pendente (o `mascot_jacare.svg` pode ser usado como base)
