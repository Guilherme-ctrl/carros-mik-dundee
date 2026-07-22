# Permissões e Papéis

## Papéis (roles)

| Role | Código | Plataforma | Descrição |
|------|--------|-----------|-----------|
| Admin Central | `central_admin` | Web | Acesso total — configura e opera |
| Operador Central | `central_operator` | Web | Opera o dashboard, despacha carros |
| Líder de Mesa | `table_leader` | Web | Abre solicitações da sua mesa |
| Motorista | `driver` | Mobile | Recebe e executa missões |

> No MVP, `central_admin` e `central_operator` podem ser o mesmo perfil. Separar apenas se houver necessidade de restringir cadastros.

---

## Matriz de permissões

### Gestão de usuários e papéis

| Ação | central_admin | central_operator | table_leader | driver |
|------|:---:|:---:|:---:|:---:|
| Criar usuários | ✅ | ❌ | ❌ | ❌ |
| Editar papel de usuário | ✅ | ❌ | ❌ | ❌ |
| Inativar usuário | ✅ | ❌ | ❌ | ❌ |
| Ver lista de usuários | ✅ | ✅ | ❌ | ❌ |

### Cadastro de Líderes

| Ação | central_admin | central_operator | table_leader | driver |
|------|:---:|:---:|:---:|:---:|
| Criar líder | ✅ | ✅ | ❌ | ❌ |
| Editar líder | ✅ | ✅ | ❌ | ❌ |
| Inativar líder | ✅ | ✅ | ❌ | ❌ |
| Listar líderes | ✅ | ✅ | ✅ (só o próprio) | ❌ |

### Cadastro de Carros

| Ação | central_admin | central_operator | table_leader | driver |
|------|:---:|:---:|:---:|:---:|
| Criar carro | ✅ | ✅ | ❌ | ❌ |
| Editar carro | ✅ | ✅ | ❌ | ❌ |
| Mudar status operacional | ✅ | ✅ | ❌ | ✅ (próprio carro) |
| Listar carros | ✅ | ✅ | ✅ (ver status) | ✅ (próprio) |

### Solicitações

| Ação | central_admin | central_operator | table_leader | driver |
|------|:---:|:---:|:---:|:---:|
| Criar solicitação | ✅ | ✅ | ✅ | ❌ |
| Editar solicitação (aberta) | ✅ | ✅ | ✅ (própria) | ❌ |
| Cancelar solicitação | ✅ | ✅ | ✅ (própria, se aberta) | ❌ |
| Ver todas as solicitações | ✅ | ✅ | ❌ | ❌ |
| Ver próprias solicitações | ✅ | ✅ | ✅ | ❌ |
| Atribuir carro | ✅ | ✅ | ❌ | ❌ |
| Ver solicitações atribuídas | ✅ | ✅ | ✅ (próprias) | ✅ (próprias missões) |

### Missões (visão do motorista)

| Ação | central_admin | central_operator | table_leader | driver |
|------|:---:|:---:|:---:|:---:|
| Ver missão atribuída | ✅ | ✅ | ❌ | ✅ |
| Atualizar status da missão | ✅ | ✅ | ❌ | ✅ |
| Concluir missão | ✅ | ✅ | ❌ | ✅ |

### Localização

| Ação | central_admin | central_operator | table_leader | driver |
|------|:---:|:---:|:---:|:---:|
| Publicar localização | — | — | — | ✅ |
| Ver localização de todos os carros | ✅ | ✅ | ❌ | ❌ |
| Ver própria localização | — | — | — | ✅ |

### Comunicação (comentários)

| Ação | central_admin | central_operator | table_leader | driver |
|------|:---:|:---:|:---:|:---:|
| Comentar em solicitação | ✅ | ✅ | ✅ (próprias) | ✅ (atribuídas) |
| Ver comentários | ✅ | ✅ | ✅ (próprias) | ✅ (atribuídas) |

---

## Implementação no Supabase

### Armazenamento de role

```sql
-- user_roles: vincula auth.users ao papel
CREATE TABLE user_roles (
  user_id UUID REFERENCES auth.users(id) PRIMARY KEY,
  role TEXT NOT NULL CHECK (role IN ('central_admin','central_operator','table_leader','driver')),
  created_at TIMESTAMPTZ DEFAULT now()
);
```

### RLS — exemplo para solicitações

```sql
-- Líderes veem apenas suas próprias solicitações
CREATE POLICY "leaders_see_own_requests" ON requests
  FOR SELECT USING (
    auth.uid() = leader_user_id
    OR EXISTS (
      SELECT 1 FROM user_roles
      WHERE user_id = auth.uid()
      AND role IN ('central_admin', 'central_operator')
    )
  );
```

### Helper function

```sql
CREATE OR REPLACE FUNCTION get_user_role()
RETURNS TEXT AS $$
  SELECT role FROM user_roles WHERE user_id = auth.uid();
$$ LANGUAGE SQL STABLE;
```

---

## Fluxo de criação de usuários

1. Administrador cria usuário via Supabase Auth (email + senha temporária)
2. Administrador insere role em `user_roles`
3. Usuário faz login e troca senha (opcional no MVP)

> No MVP não há auto-cadastro. Todos os usuários são criados pela Mesa Central antes do evento.
