# Domínio

## Glossário

| Termo | Definição |
|-------|-----------|
| **Gincana** | Evento competitivo com equipes resolvendo provas ao longo do dia em Blumenau |
| **Mesa** | Local físico onde uma equipe da gincana trabalha para resolver provas |
| **Líder de Mesa** | Responsável por coordenar a equipe de uma Mesa |
| **Prova** | Desafio ou tarefa dentro da gincana |
| **Etapa** | Subdivisão de uma prova (numerada: 1, 2, 3...) |
| **Solicitação** | Pedido de apoio externo criado por um Líder de Mesa — o objeto central do sistema |
| **Carro** | Veículo de apoio da gincana com piloto e (opcionalmente) copiloto |
| **Missão** | Uma solicitação que foi atribuída a um carro específico |
| **Despacho** | Ação da Mesa Central de atribuir um carro a uma solicitação |
| **Status** | Estado atual de uma solicitação/missão dentro do fluxo |
| **Mesa Central** | Ponto de coordenação central da operação de carros |

---

## Entidades principais

### Solicitação (`Request`)

Objeto central do sistema. Criado pelo Líder de Mesa, gerenciado pela Mesa Central.

```
Request
  id              UUID
  proof           string    -- nome/número da prova
  stage           string    -- etapa dentro da prova
  leader_id       UUID → Leader
  street          string
  number          string
  neighborhood    string
  objective       text      -- o que o carro deve fazer lá
  maps_link       string?   -- link do Google Maps
  notes           text?     -- observações adicionais
  status          enum      -- ver fluxo de status
  assigned_car_id UUID? → Car
  created_at      timestamptz
  updated_at      timestamptz
```

### Líder (`Leader`)

Cadastro de líderes de mesa. Não é necessariamente o usuário do sistema — é uma entidade de dados vinculada a um usuário.

```
Leader
  id              UUID
  name            string
  phone           string
  table_name      string?   -- nome da mesa (ex: "Mesa 7")
  user_id         UUID? → auth.users  -- pode ter login próprio
  is_active       boolean
  created_at      timestamptz
```

### Carro (`Car`)

Veículo de apoio registrado no sistema.

```
Car
  id              UUID
  number          string    -- identificador do carro (ex: "03", "07")
  pilot_name      string
  copilot_name    string?
  pilot_phone     string
  copilot_phone   string?
  operational_status  enum  -- available | on_mission | offline | unavailable
  driver_user_id  UUID? → auth.users  -- usuário mobile do motorista
  created_at      timestamptz
  updated_at      timestamptz
```

### Histórico de Status (`RequestHistory`)

Linha do tempo de cada mudança de status de uma solicitação.

```
RequestHistory
  id              UUID
  request_id      UUID → Request
  from_status     enum?     -- null quando é criação
  to_status       enum
  changed_by      UUID → auth.users
  changed_at      timestamptz
  notes           text?
```

### Comentário (`RequestComment`)

Comunicação textual vinculada a uma solicitação.

```
RequestComment
  id              UUID
  request_id      UUID → Request
  author_id       UUID → auth.users
  author_name     string    -- desnormalizado para exibição
  content         text
  created_at      timestamptz
```

### Localização do Carro (`CarLocation`)

Ponto GPS publicado periodicamente pelo app do motorista.

```
CarLocation
  id              UUID
  car_id          UUID → Car
  latitude        float8
  longitude       float8
  accuracy        float4?
  recorded_at     timestamptz
```

> Somente o último ponto por carro é necessário para operação. Histórico pode ser truncado ou não salvo no MVP.

### Notificação (`Notification`)

Aviso enviado ao usuário dentro do sistema.

```
Notification
  id              UUID
  user_id         UUID → auth.users
  request_id      UUID? → Request
  type            enum  -- mission_assigned | status_updated | comment_added
  title           string
  body            string
  read_at         timestamptz?
  created_at      timestamptz
```

---

## Relacionamentos

```
Leader (1) ──< Request (N)          -- um líder abre muitas solicitações
Car (1) ──< Request (N)             -- um carro executa muitas missões (sequencialmente)
Request (1) ──< RequestHistory (N)  -- cada solicitação tem muitas entradas de histórico
Request (1) ──< RequestComment (N)  -- cada solicitação tem muitos comentários
Car (1) ──< CarLocation (N)         -- cada carro tem muitas posições GPS
auth.users (1) ──< Notification (N) -- cada usuário tem muitas notificações
```

---

## Invariantes de domínio

1. Uma solicitação só pode ter **um carro atribuído por vez**
2. Um carro só pode estar em **uma missão ativa por vez** (status `on_the_way`, `on_site`, `returning`)
3. O status só avança de acordo com as transições definidas no fluxo
4. Uma solicitação `cancelled` ou `completed` não pode mudar de status
5. A localização GPS só é publicada quando o motorista está logado e com missão ativa (ou quando o app está aberto)
6. `created_at` é sempre GMT-3 exibido, UTC armazenado

---

## Status do carro vs. Status da missão

São entidades separadas:

| Car.operational_status | Quando muda |
|------------------------|-------------|
| `available` | Padrão; quando missão é concluída ou cancelada |
| `on_mission` | Quando carro é atribuído a uma solicitação |
| `offline` | Motorista encerra turno |
| `unavailable` | Carro com problema mecânico ou indisponível |

| Request.status | Significado |
|----------------|-------------|
| `open` | Aguardando análise da Mesa Central |
| `under_review` | Mesa Central viu e está avaliando |
| `car_assigned` | Carro designado, aguardando partida |
| `on_the_way` | Carro a caminho do destino |
| `on_site` | Carro chegou ao local |
| `returning` | Carro retornando (se necessário) |
| `completed` | Missão concluída |
| `cancelled` | Cancelada pelo Líder ou Mesa Central |
