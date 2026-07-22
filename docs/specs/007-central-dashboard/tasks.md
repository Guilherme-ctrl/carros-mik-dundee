# Tasks — 007 Dashboard da Mesa Central

- [ ] **T07.1** Criar `web/src/features/dashboard/DashboardPage.tsx` com layout grid de três colunas
- [ ] **T07.2** Criar `RequestsPanel.tsx` com lista ordenada por `created_at` ASC, filtro de status
- [ ] **T07.3** Criar `RequestCard.tsx` com prova, líder, endereço, status badge, tempo decorrido
- [ ] **T07.4** Criar `CarsPanel.tsx` com lista de carros, status badge, piloto/copiloto
- [ ] **T07.5** Criar `CarCard.tsx` com número, status, piloto, copiloto, telefone e botão "Atribuir"
- [ ] **T07.6** Instalar dependência de mapas (`@react-google-maps/api` ou `react-leaflet`)
- [ ] **T07.7** Criar `MapPanel.tsx` com `LoadScript` + `GoogleMap` centralizado em Blumenau
- [ ] **T07.8** Criar `CarMarker.tsx` com ícone colorido por status + número do carro
- [ ] **T07.9** Criar `RequestDetailSidebar.tsx` que abre ao clicar em solicitação (sliding panel)
- [ ] **T07.10** Adicionar hook `useRequests` com override para buscar todas as solicitações (central)
- [ ] **T07.11** Adicionar hook `useCarLocations` com Realtime para atualizar marcadores
- [ ] **T07.12** Adicionar Realtime em `requests` para atualizar painel sem refresh
- [ ] **T07.13** Adicionar Realtime em `cars` para atualizar status no painel
- [ ] **T07.14** Implementar filtro de status em `RequestsPanel` e `CarsPanel`
- [ ] **T07.15** Exibir contador de solicitações abertas no header do `RequestsPanel`
- [ ] **T07.16** Adicionar indicador "sem sinal" para carros sem posição há > 2 minutos
- [ ] **T07.17** Testar em viewport 1280px e 768px (tablet)
