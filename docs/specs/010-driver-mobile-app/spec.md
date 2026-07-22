# 010 — App Mobile do Motorista

## Contexto

O motorista usa exclusivamente o app Flutter no celular. A interface deve ser simples, com botões grandes e ação principal em destaque. O copiloto opera o celular enquanto o piloto dirige.

## Objetivo

Telas do motorista no app Flutter: lista de missões, detalhe de missão ativa e atualização de status com um toque.

## Problema

O motorista precisa de uma interface operacional que funcione one-hand, com texto legível, botões grandes e acesso direto ao Maps.

## Escopo

- Tela inicial: lista de missões atribuídas ao carro do motorista
- Tela de missão ativa: detalhe completo + botões de status
- Atualização de status (iniciar, chegar, retornar, concluir)
- Botão "Abrir no Maps" com link da solicitação
- Histórico de missões do dia na tela inicial (seção inferior)
- Atualização em tempo real quando nova missão é atribuída

## Fora do escopo

- Comunicação por comentários (story 014)
- Notificações push FCM (story 012)
- Mapa com rota sugerida

## Regras de negócio

- RN-10.1: Motorista vê apenas missões atribuídas ao seu carro (`assigned_car_id = driver's car id`)
- RN-10.2: Missão "ativa" é a única com status `car_assigned`, `on_the_way`, `on_site` ou `returning`
- RN-10.3: Botão de ação principal muda conforme status: "Iniciar → Cheguei → Retornando → Concluir"
- RN-10.4: Ao tocar "Abrir no Maps": abre `maps_link` se disponível; senão abre Google Maps com endereço formatado
- RN-10.5: Motorista não pode cancelar missão — apenas Mesa Central pode
- RN-10.6: Tela em modo landscape deve funcionar (alguns usam celular deitado)

## Critérios de aceite

- [ ] Tela inicial exibe missão ativa em destaque (card grande) e histórico do dia abaixo
- [ ] Missão ativa exibe: prova, etapa, endereço completo, objetivo, observações, líder e telefone
- [ ] Botão "Abrir no Maps" presente e funcional
- [ ] Botão de status: grande, rosa, texto claro, muda conforme estado atual
- [ ] Ao tocar no botão de status: spinner de loading → confirmação → atualização do card
- [ ] Nova missão recebida enquanto app aberto: card aparece na tela sem refresh
- [ ] Histórico do dia lista missões concluídas e canceladas
- [ ] Sem missão ativa: estado vazio com mascote jacaré e "Aguardando missão..."
- [ ] App funcional em modo landscape

## Checklist técnico

- [ ] Criar `MissionsModule` com rota `/missions/`
- [ ] Criar entidade `Mission` em `domain/entities/`
- [ ] Criar use case `GetMyMissions` → query com `assigned_car_id` do carro do motorista
- [ ] Criar use case `UpdateMissionStatus` → `supabase.rpc('update_request_status')`
- [ ] Criar `MissionsCubit` com states: Loading, ActiveMission, NoActiveMission, Error
- [ ] Criar `MissionsPage` com `ActiveMissionCard` e `MissionHistoryList`
- [ ] Criar `ActiveMissionCard` com todos os campos e botão de ação
- [ ] Criar `MissionActionButton` — botão grande rosa com texto e ícone por estado
- [ ] Implementar `url_launcher` para abrir Maps
- [ ] Subscription Realtime em `requests` filtrada por `assigned_car_id` do carro do motorista
- [ ] Buscar `car_id` do motorista logado em `cars WHERE driver_user_id = auth.uid()`
- [ ] Testar em emulador Android e device físico

## Riscos

- Motorista pode não ter `driver_user_id` configurado no carro → app não consegue buscar missões → mostrar erro claro "Carro não configurado para este usuário"
- Conexão 4G instável durante o evento pode causar falha no update de status → retry automático com feedback visual

## Observações para code review

- `MissionsPage` não deve ter lógica de negócio — toda lógica no `MissionsCubit`
- O `car_id` do motorista deve ser cacheado em `shared_preferences` após o login para não buscar toda vez
- `url_launcher` deve verificar se tem `maps_link` antes de tentar abrir Maps pelo endereço
