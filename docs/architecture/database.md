# Arquitetura — Banco de Dados

## Visão geral

PostgreSQL hospedado no Supabase. RLS ativo em todas as tabelas. Timezone UTC no banco, GMT-3 na exibição.

---

## Schema completo

### `user_roles`

Vincula usuários Supabase Auth aos papéis do sistema.

```sql
CREATE TABLE user_roles (
  user_id  UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  role     TEXT NOT NULL CHECK (role IN (
             'central_admin', 'central_operator', 'table_leader', 'driver'
           )),
  created_at TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE user_roles ENABLE ROW LEVEL SECURITY;

-- Qualquer autenticado vê o próprio papel
CREATE POLICY "user_roles_select_own" ON user_roles
  FOR SELECT USING (auth.uid() = user_id);

-- Apenas admin insere/edita
CREATE POLICY "user_roles_admin_all" ON user_roles
  USING (get_user_role() = 'central_admin');
```

---

### `leaders`

Cadastro de líderes de mesa.

```sql
CREATE TABLE leaders (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name        TEXT NOT NULL,
  phone       TEXT NOT NULL,
  table_name  TEXT,                      -- ex: "Mesa 7"
  user_id     UUID REFERENCES auth.users(id),  -- login próprio (opcional)
  is_active   BOOLEAN NOT NULL DEFAULT true,
  created_at  TIMESTAMPTZ DEFAULT now(),
  updated_at  TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE leaders ENABLE ROW LEVEL SECURITY;

CREATE POLICY "leaders_select_authenticated" ON leaders
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "leaders_write_central" ON leaders
  FOR ALL USING (get_user_role() IN ('central_admin', 'central_operator'));
```

---

### `cars`

Cadastro de veículos de apoio.

```sql
CREATE TYPE car_operational_status AS ENUM (
  'available', 'on_mission', 'offline', 'unavailable'
);

CREATE TABLE cars (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  number              TEXT NOT NULL UNIQUE,    -- ex: "03"
  pilot_name          TEXT NOT NULL,
  copilot_name        TEXT,
  pilot_phone         TEXT NOT NULL,
  copilot_phone       TEXT,
  operational_status  car_operational_status NOT NULL DEFAULT 'available',
  driver_user_id      UUID REFERENCES auth.users(id),  -- usuário mobile
  created_at          TIMESTAMPTZ DEFAULT now(),
  updated_at          TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE cars ENABLE ROW LEVEL SECURITY;

CREATE POLICY "cars_select_authenticated" ON cars
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "cars_write_central" ON cars
  FOR ALL USING (get_user_role() IN ('central_admin', 'central_operator'));

-- Motorista pode atualizar status operacional do próprio carro
CREATE POLICY "cars_driver_update_own" ON cars
  FOR UPDATE USING (driver_user_id = auth.uid());
```

---

### `requests`

Solicitações abertas pelos líderes.

```sql
CREATE TYPE request_status AS ENUM (
  'open', 'under_review', 'car_assigned',
  'on_the_way', 'on_site', 'returning',
  'completed', 'cancelled'
);

CREATE TABLE requests (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  proof            TEXT NOT NULL,         -- nome/número da prova
  stage            TEXT NOT NULL,         -- etapa
  leader_id        UUID NOT NULL REFERENCES leaders(id),
  leader_user_id   UUID REFERENCES auth.users(id),  -- desnormalizado para RLS
  street           TEXT NOT NULL,
  number           TEXT NOT NULL,
  neighborhood     TEXT NOT NULL,
  objective        TEXT NOT NULL,
  maps_link        TEXT,
  notes            TEXT,
  status           request_status NOT NULL DEFAULT 'open',
  assigned_car_id  UUID REFERENCES cars(id),
  created_at       TIMESTAMPTZ DEFAULT now(),
  updated_at       TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE requests ENABLE ROW LEVEL SECURITY;

-- Central vê tudo
CREATE POLICY "requests_central_all" ON requests
  FOR ALL USING (get_user_role() IN ('central_admin', 'central_operator'));

-- Líder vê próprias solicitações
CREATE POLICY "requests_leader_own" ON requests
  FOR SELECT USING (leader_user_id = auth.uid());

CREATE POLICY "requests_leader_insert" ON requests
  FOR INSERT WITH CHECK (
    leader_user_id = auth.uid()
    AND get_user_role() = 'table_leader'
  );

CREATE POLICY "requests_leader_cancel" ON requests
  FOR UPDATE USING (
    leader_user_id = auth.uid()
    AND status IN ('open', 'under_review')
  );

-- Motorista vê missões atribuídas ao seu carro
CREATE POLICY "requests_driver_assigned" ON requests
  FOR SELECT USING (
    assigned_car_id IN (
      SELECT id FROM cars WHERE driver_user_id = auth.uid()
    )
  );

CREATE POLICY "requests_driver_update_status" ON requests
  FOR UPDATE USING (
    assigned_car_id IN (
      SELECT id FROM cars WHERE driver_user_id = auth.uid()
    )
    AND status IN ('car_assigned', 'on_the_way', 'on_site', 'returning')
  );
```

---

### `request_history`

Linha do tempo de mudanças de status.

```sql
CREATE TABLE request_history (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id   UUID NOT NULL REFERENCES requests(id) ON DELETE CASCADE,
  from_status  request_status,    -- null na criação
  to_status    request_status NOT NULL,
  changed_by   UUID NOT NULL REFERENCES auth.users(id),
  notes        TEXT,
  changed_at   TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE request_history ENABLE ROW LEVEL SECURITY;

-- Mesmas políticas de visibilidade que requests
CREATE POLICY "history_central_all" ON request_history
  FOR ALL USING (get_user_role() IN ('central_admin', 'central_operator'));

CREATE POLICY "history_leader_own" ON request_history
  FOR SELECT USING (
    request_id IN (
      SELECT id FROM requests WHERE leader_user_id = auth.uid()
    )
  );

CREATE POLICY "history_driver_assigned" ON request_history
  FOR SELECT USING (
    request_id IN (
      SELECT id FROM requests
      WHERE assigned_car_id IN (
        SELECT id FROM cars WHERE driver_user_id = auth.uid()
      )
    )
  );

-- Qualquer autenticado pode inserir (com validação via triggers)
CREATE POLICY "history_insert_authenticated" ON request_history
  FOR INSERT WITH CHECK (changed_by = auth.uid());
```

---

### `request_comments`

Comunicação textual por solicitação.

```sql
CREATE TABLE request_comments (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id  UUID NOT NULL REFERENCES requests(id) ON DELETE CASCADE,
  author_id   UUID NOT NULL REFERENCES auth.users(id),
  author_name TEXT NOT NULL,   -- desnormalizado para exibição
  content     TEXT NOT NULL,
  created_at  TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE request_comments ENABLE ROW LEVEL SECURITY;

-- Central vê todos
CREATE POLICY "comments_central_all" ON request_comments
  FOR ALL USING (get_user_role() IN ('central_admin', 'central_operator'));

-- Líder: vê e comenta nas próprias solicitações
CREATE POLICY "comments_leader_own" ON request_comments
  FOR ALL USING (
    request_id IN (
      SELECT id FROM requests WHERE leader_user_id = auth.uid()
    )
  );

-- Motorista: vê e comenta nas missões atribuídas
CREATE POLICY "comments_driver_assigned" ON request_comments
  FOR ALL USING (
    request_id IN (
      SELECT id FROM requests
      WHERE assigned_car_id IN (
        SELECT id FROM cars WHERE driver_user_id = auth.uid()
      )
    )
  );
```

---

### `car_locations`

Posições GPS dos carros.

```sql
CREATE TABLE car_locations (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  car_id       UUID NOT NULL REFERENCES cars(id) ON DELETE CASCADE,
  latitude     FLOAT8 NOT NULL,
  longitude    FLOAT8 NOT NULL,
  accuracy     FLOAT4,
  recorded_at  TIMESTAMPTZ DEFAULT now(),
  UNIQUE(car_id)   -- UPSERT por car_id — mantém apenas última posição
);

ALTER TABLE car_locations ENABLE ROW LEVEL SECURITY;

-- Central vê todos
CREATE POLICY "locations_central_select" ON car_locations
  FOR SELECT USING (get_user_role() IN ('central_admin', 'central_operator'));

-- Motorista insere/atualiza própria posição
CREATE POLICY "locations_driver_upsert" ON car_locations
  FOR ALL USING (
    car_id IN (
      SELECT id FROM cars WHERE driver_user_id = auth.uid()
    )
  );
```

> Para UPSERT por `car_id`: `ON CONFLICT (car_id) DO UPDATE SET latitude=..., longitude=..., recorded_at=now()`

---

### `notifications`

```sql
CREATE TYPE notification_type AS ENUM (
  'mission_assigned', 'status_updated', 'comment_added'
);

CREATE TABLE notifications (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  request_id  UUID REFERENCES requests(id) ON DELETE SET NULL,
  type        notification_type NOT NULL,
  title       TEXT NOT NULL,
  body        TEXT NOT NULL,
  read_at     TIMESTAMPTZ,
  created_at  TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

CREATE POLICY "notifications_own" ON notifications
  FOR ALL USING (user_id = auth.uid());
```

---

## Helper functions

```sql
-- Role do usuário autenticado
CREATE OR REPLACE FUNCTION get_user_role()
RETURNS TEXT AS $$
  SELECT role FROM user_roles WHERE user_id = auth.uid();
$$ LANGUAGE SQL STABLE SECURITY DEFINER;

-- Trigger para updated_at automático
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Aplicar em requests e cars
CREATE TRIGGER requests_updated_at
  BEFORE UPDATE ON requests
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER cars_updated_at
  BEFORE UPDATE ON cars
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
```

---

## Realtime — quais tabelas publicar

No Supabase Dashboard, habilitar Realtime para:

| Tabela | Eventos | Quem ouve |
|--------|---------|-----------|
| `requests` | INSERT, UPDATE | Mesa Central, Líder (próprias) |
| `request_history` | INSERT | Mesa Central, Líder, Motorista |
| `request_comments` | INSERT | Mesa Central, Líder, Motorista |
| `car_locations` | INSERT, UPDATE | Mesa Central |
| `notifications` | INSERT | Usuário destinatário |
| `cars` | UPDATE | Mesa Central |

---

## Índices recomendados

```sql
CREATE INDEX requests_leader_user_idx ON requests(leader_user_id);
CREATE INDEX requests_status_idx ON requests(status);
CREATE INDEX requests_car_idx ON requests(assigned_car_id);
CREATE INDEX request_history_request_idx ON request_history(request_id);
CREATE INDEX request_comments_request_idx ON request_comments(request_id);
CREATE INDEX notifications_user_idx ON notifications(user_id, read_at);
```
