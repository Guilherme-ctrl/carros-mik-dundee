# 007 — Dashboard da Mesa Central

## Contexto

A Mesa Central é o coração operacional do sistema. A interface deve permitir visão simultânea de tudo que está acontecendo: solicitações abertas, carros disponíveis e posição de todos os carros no mapa.

## Objetivo

Dashboard de três painéis (solicitações | carros | mapa) com atualização em tempo real para a Mesa Central.

## Problema

Sem o dashboard, a Mesa Central não tem visão centralizada da operação e precisa recorrer a WhatsApp e memória para saber o que está acontecendo.

## Escopo

- Painel de solicitações abertas com status, prova, líder e endereço
- Painel de carros com status operacional, piloto e copiloto
- Mapa com marcadores de posição de todos os carros
- Atualização em tempo real de todos os painéis
- Filtros por status de solicitação e status de carro
- Acesso ao detalhe de cada solicitação

## Fora do escopo

- Atribuição de carro (story 008)
- Edição de solicitação pelo painel central
- Métricas e gráficos analíticos

## Regras de negócio

- RN-07.1: Mesa Central vê TODAS as solicitações (sem filtro por líder)
- RN-07.2: Solicitações ordenadas por `created_at` ASC (mais antigas primeiro — fila)
- RN-07.3: Solicitações com status `completed` e `cancelled` ficam em seção "Histórico" — não na fila principal
- RN-07.4: Mapa centra inicialmente em Blumenau, SC
- RN-07.5: Marcadores de carros exibem número e status; cor do marcador segue status operacional
- RN-07.6: Carros sem posição GPS recente (> 2 min) exibem marcador cinza "sem sinal"
- RN-07.7: Clicar em solicitação abre painel lateral com detalhe completo

## Critérios de aceite

- [ ] Painel esquerdo lista solicitações ativas (open, under_review, car_assigned, on_the_way, on_site, returning)
- [ ] Painel central lista carros com status colorido
- [ ] Mapa exibe marcadores de todos os carros com posição recente
- [ ] Nova solicitação criada por qualquer líder aparece no painel em < 3 segundos
- [ ] Status de carro mudado aparece no painel em < 3 segundos
- [ ] Filtro por status funciona sem reload da página
- [ ] Clicar em solicitação abre detalhe lateral com todas as informações
- [ ] Contador de solicitações abertas visível no header do painel
- [ ] Layout responsivo: funcional em tablet (768px) e ótimo em desktop (1280px)
- [ ] Página `/dashboard` redireciona para `/login` se não autenticado como central

## Checklist técnico

- [ ] Criar `web/src/features/dashboard/DashboardPage.tsx` com layout de três colunas
- [ ] Criar `web/src/features/dashboard/RequestsPanel.tsx`
- [ ] Criar `web/src/features/dashboard/CarsPanel.tsx`
- [ ] Criar `web/src/features/dashboard/MapPanel.tsx`
- [ ] Criar `web/src/features/dashboard/RequestDetailSidebar.tsx`
- [ ] Instalar e configurar `@react-google-maps/api` ou `react-leaflet`
- [ ] `useRequests({ allRequests: true })` para central — sem filtro de `leader_user_id`
- [ ] `useCars()` para lista de carros com status
- [ ] `useCarLocations()` com Realtime para atualizar marcadores
- [ ] `useRealtime('requests', handler)` para fila em tempo real
- [ ] `useRealtime('cars', handler)` para status de carros
- [ ] Filtros de status por radio/checkbox no topo de cada painel
- [ ] Configurar centro do mapa: `{ lat: -26.9194, lng: -49.0661 }` (Blumenau, SC)
- [ ] `RequestCard` component reutilizável

## Riscos

- Três canais Realtime simultâneos podem causar latência — testar em condições de evento
- Google Maps requer billing configurado — testar com chave de desenvolvimento antes
- Layout de três painéis pode ser difícil em telas < 1280px — definir breakpoints adequados

## Observações para code review

- Cada painel deve ter seu próprio hook de Realtime — não um único canal para tudo
- Marcadores no mapa não devem re-renderizar todos quando apenas um carro muda de posição
- `RequestDetailSidebar` deve ser um painel deslizante, não um modal — mantém visibilidade do mapa
