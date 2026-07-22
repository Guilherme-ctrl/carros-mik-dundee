# Requisitos

## Requisitos Funcionais

### RF-01 — Autenticação

- RF-01.1: Usuário se autentica com email e senha
- RF-01.2: Sessão persiste após fechar e reabrir o app/browser
- RF-01.3: Logout encerra sessão e para transmissão de GPS (mobile)
- RF-01.4: Não há auto-cadastro — usuários criados pela Mesa Central
- RF-01.5: Papel do usuário determina o que é exibido após login

### RF-02 — Gestão de Líderes

- RF-02.1: Mesa Central cadastra líderes com nome, telefone e mesa
- RF-02.2: Mesa Central edita e inativa líderes
- RF-02.3: Campo "líder" na solicitação é um dropdown alimentado pelo cadastro de líderes ativos
- RF-02.4: Líderes inativos não aparecem no dropdown de abertura de solicitação

### RF-03 — Gestão de Carros

- RF-03.1: Mesa Central cadastra carros com número, piloto, copiloto e telefones
- RF-03.2: Mesa Central altera status operacional do carro manualmente
- RF-03.3: Sistema altera automaticamente `operational_status` do carro ao atribuir missão (`available → on_mission`) e ao concluir/cancelar (`on_mission → available`)
- RF-03.4: Mesa Central vê status de todos os carros em tempo real
- RF-03.5: Motorista vê status e dados do próprio carro no app

### RF-04 — Abertura de Solicitação

- RF-04.1: Líder abre solicitação via formulário web com campos: prova, etapa, líder (dropdown), rua, número, bairro, objetivo, link Maps (opcional), observações (opcional)
- RF-04.2: Sistema registra `created_at` automaticamente em UTC, exibido em GMT-3
- RF-04.3: Solicitação criada com status inicial `open`
- RF-04.4: Líder pode cancelar solicitação própria enquanto status for `open` ou `under_review`
- RF-04.5: Líder vê lista das próprias solicitações com status atual

### RF-05 — Dashboard da Mesa Central

- RF-05.1: Mesa Central vê painel com três áreas: solicitações abertas, carros disponíveis, mapa
- RF-05.2: Todas as atualizações aparecem em tempo real (sem refresh manual)
- RF-05.3: Solicitações ordenadas por `created_at` (mais antigas primeiro)
- RF-05.4: Mesa Central pode filtrar solicitações por status
- RF-05.5: Mesa Central acessa detalhe completo de qualquer solicitação
- RF-05.6: Mesa Central vê carros com status, número, piloto e copiloto

### RF-06 — Atribuição de Missão

- RF-06.1: Mesa Central seleciona uma solicitação aberta e escolhe um carro disponível
- RF-06.2: Apenas carros com `operational_status = available` podem ser atribuídos
- RF-06.3: Ao atribuir: status da solicitação muda para `car_assigned`, carro muda para `on_mission`
- RF-06.4: Motorista recebe notificação em tempo real
- RF-06.5: Líder de Mesa recebe atualização de status em tempo real
- RF-06.6: Mesa Central pode reatribuir (cancela atribuição atual, designa novo carro)

### RF-07 — Rastreamento de Localização

- RF-07.1: App mobile do motorista transmite GPS a cada 10 segundos quando aberto
- RF-07.2: Mesa Central visualiza posição de todos os carros no mapa
- RF-07.3: Mapa exibe marcadores com número do carro e status operacional
- RF-07.4: Transmissão de GPS para quando o motorista fecha o app
- RF-07.5: Se não houver posição recente (> 2 min), marcador exibe como "sem sinal"

### RF-08 — Atualização de Status pelo Motorista

- RF-08.1: Motorista vê botão de ação conforme status atual da missão
- RF-08.2: Motorista pode avançar status: iniciar → chegar → retornar (opcional) → concluir
- RF-08.3: Cada mudança de status registra entrada em `request_history`
- RF-08.4: Mesa Central e Líder veem mudança de status em tempo real

### RF-09 — Comunicação por Comentários

- RF-09.1: Líder, Mesa Central e Motorista podem comentar em uma solicitação
- RF-09.2: Comentários exibidos em ordem cronológica com nome do autor e horário
- RF-09.3: Novos comentários aparecem em tempo real para todos os envolvidos
- RF-09.4: Botão de WhatsApp disponível na solicitação para comunicação direta com piloto ou líder

### RF-10 — Compartilhamento WhatsApp

- RF-10.1: Qualquer tela de detalhe de solicitação tem botão "Compartilhar no WhatsApp"
- RF-10.2: Texto gerado segue o formato definido (prova, líder, telefone, endereço, maps, objetivo)
- RF-10.3: Web: copia para clipboard com feedback visual (toast)
- RF-10.4: Mobile: abre WhatsApp com texto via `url_launcher`

### RF-11 — Notificações

- RF-11.1: Motorista recebe notificação ao ter missão atribuída
- RF-11.2: Notificação inclui número do carro, endereço e prova
- RF-11.3: Líder recebe notificação no browser quando seu status de solicitação muda
- RF-11.4: Notificações ficam registradas e podem ser marcadas como lidas

### RF-12 — Histórico

- RF-12.1: Toda mudança de status registra entrada em `request_history` com who, when, from, to
- RF-12.2: Histórico visível no detalhe da solicitação (timeline)
- RF-12.3: Mesa Central acessa histórico completo do dia

### RF-13 — Filtros e Ordenação

- RF-13.1: Dashboard permite filtrar solicitações por status
- RF-13.2: Dashboard permite filtrar carros por status operacional
- RF-13.3: Lista de solicitações do Líder ordenada por created_at desc

---

## Requisitos Não Funcionais

### RNF-01 — Performance

- RNF-01.1: Atualizações em tempo real devem chegar em < 3 segundos via Supabase Realtime
- RNF-01.2: App mobile deve iniciar em < 3 segundos em dispositivos mid-range
- RNF-01.3: Dashboard web deve carregar dados iniciais em < 2 segundos
- RNF-01.4: Transmissão de GPS não deve consumir mais de 5% de bateria/hora

### RNF-02 — Disponibilidade

- RNF-02.1: Sistema deve tolerar quedas momentâneas de conexão sem crash (retry automático)
- RNF-02.2: App mobile deve exibir estado amigável quando offline ("Sem conexão — tentando reconectar")
- RNF-02.3: Supabase free tier é suficiente para o volume do MVP (< 500 conexões simultâneas)

### RNF-03 — Segurança

- RNF-03.1: RLS ativo em todas as tabelas — nenhum dado acessível sem autenticação
- RNF-03.2: Motorista só vê dados das próprias missões
- RNF-03.3: Líder só vê dados das próprias solicitações
- RNF-03.4: Tokens de sessão armazenados em `flutter_secure_storage` (não shared_preferences)
- RNF-03.5: Chave `anon` do Supabase é pública — nunca expor `service_role`

### RNF-04 — Rastreabilidade

- RNF-04.1: Toda mudança de status de missão é registrada com usuário e timestamp
- RNF-04.2: Comentários nunca são deletados (soft delete se necessário)
- RNF-04.3: Posições GPS armazenadas com timestamp preciso

### RNF-05 — Escalabilidade

- RNF-05.1: Sistema deve suportar 20 carros simultâneos sem degradação
- RNF-05.2: Sistema deve suportar 30 mesas criando solicitações ao mesmo tempo
- RNF-05.3: Canais Realtime separados por tabela — não um canal único para tudo

### RNF-06 — Observabilidade

- RNF-06.1: Logs de Edge Functions disponíveis no painel Supabase
- RNF-06.2: Erros do app mobile exibem mensagem amigável + log em debug mode
- RNF-06.3: Painel Supabase é suficiente para observabilidade no MVP

### RNF-07 — Uso em Evento ao Vivo

- RNF-07.1: Sistema deve funcionar em rede 4G (sem dependência de WiFi exclusivo)
- RNF-07.2: Interface da Mesa Central deve ser utilizável sob pressão — ações em ≤ 2 cliques
- RNF-07.3: App do motorista deve funcionar em modo one-hand (uma mão) no copiloto
- RNF-07.4: Sistema não deve requerer treinamento > 10 minutos para qualquer perfil

### RNF-08 — Responsividade

- RNF-08.1: Web funcional em tablets (768px+) e ótima em desktop (1280px+)
- RNF-08.2: Mobile otimizado para telas de 5.5" a 6.7" (maioria dos Android modernos)
- RNF-08.3: Botões com mínimo 48dp (mobile) e 44px (web touch targets)
