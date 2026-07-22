# Arquitetura — Módulos e Casos de Uso

## Flutter — Mobile (Motoristas)

### Módulos

| Módulo | Rota | Responsabilidade |
|--------|------|-----------------|
| `AuthModule` | `/auth/` | Login, sessão, logout |
| `MissionsModule` | `/missions/` | Lista e detalhe de missões do motorista |
| `LocationModule` | (serviço background) | Transmissão de GPS |
| `NotificationsModule` | `/notifications/` | Lista de notificações do motorista |

### Casos de uso — Auth

| Use Case | Input | Output |
|----------|-------|--------|
| `SignInWithEmail` | `{email, password}` | `Either<Failure, UserSession>` |
| `SignOut` | `NoParams` | `Either<Failure, Unit>` |
| `GetCurrentSession` | `NoParams` | `Either<Failure, UserSession?>` |

### Casos de uso — Missions

| Use Case | Input | Output |
|----------|-------|--------|
| `GetMyMissions` | `NoParams` | `Either<Failure, List<Mission>>` |
| `GetMissionDetail` | `{requestId}` | `Either<Failure, Mission>` |
| `UpdateMissionStatus` | `{requestId, newStatus}` | `Either<Failure, Mission>` |
| `WatchMissionUpdates` | `{requestId}` | `Stream<Mission>` |
| `AddComment` | `{requestId, content}` | `Either<Failure, Comment>` |
| `GetComments` | `{requestId}` | `Either<Failure, List<Comment>>` |

### Casos de uso — Location

| Use Case | Input | Output |
|----------|-------|--------|
| `StartLocationTracking` | `{carId}` | `Either<Failure, Unit>` |
| `StopLocationTracking` | `NoParams` | `Either<Failure, Unit>` |
| `PublishLocation` | `{carId, lat, lng, accuracy}` | `Either<Failure, Unit>` |

### Casos de uso — Notifications

| Use Case | Input | Output |
|----------|-------|--------|
| `GetMyNotifications` | `NoParams` | `Either<Failure, List<AppNotification>>` |
| `MarkAsRead` | `{notificationId}` | `Either<Failure, Unit>` |
| `WatchNotifications` | `NoParams` | `Stream<AppNotification>` |

---

## React — Web

### Features e responsabilidades

| Feature | Path | Papéis | Responsabilidade |
|---------|------|--------|-----------------|
| `auth` | `/login` | Todos | Login / logout |
| `dashboard` | `/dashboard` | Central | Painel principal (mapa + carros + solicitações) |
| `requests` | `/requests/new` | Líder | Abrir nova solicitação |
| `requests` | `/requests` | Líder | Listar próprias solicitações |
| `requests` | `/requests/:id` | Todos (com acesso) | Detalhe de solicitação |
| `leaders` | `/admin/leaders` | Central | CRUD de líderes |
| `cars` | `/admin/cars` | Central | CRUD de carros |

### Hooks principais

| Hook | Responsabilidade |
|------|-----------------|
| `useAuth` | Sessão Supabase, login, logout, role |
| `useRequests(filters)` | Lista de solicitações com filtro de status |
| `useRequest(id)` | Detalhe de uma solicitação |
| `useCars(filters)` | Lista de carros com filtro de status |
| `useLeaders` | Lista de líderes ativos |
| `useCarLocations` | Posições de todos os carros (Realtime) |
| `useAssignCar` | Mutação: atribuir carro a solicitação |
| `useUpdateStatus` | Mutação: atualizar status de solicitação |
| `useRealtime(table, handler)` | Subscription Supabase Realtime genérico |
| `useComments(requestId)` | Comentários de uma solicitação (Realtime) |

---

## Supabase — Edge Functions

### `on-request-assigned`

Disparada por Database Webhook ou trigger quando `requests.status` muda para `car_assigned`.

```typescript
// supabase/functions/on-request-assigned/index.ts
import { serve } from "https://deno.land/std/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js"

serve(async (req) => {
  const { record } = await req.json()  // requests row
  
  // Encontrar driver_user_id do carro atribuído
  const supabase = createClient(Deno.env.get('SUPABASE_URL'), Deno.env.get('SUPABASE_SERVICE_ROLE_KEY'))
  
  const { data: car } = await supabase
    .from('cars')
    .select('driver_user_id, number')
    .eq('id', record.assigned_car_id)
    .single()
  
  if (!car?.driver_user_id) return new Response('no driver', { status: 200 })
  
  // Inserir notificação no banco (Realtime entrega ao app)
  await supabase.from('notifications').insert({
    user_id: car.driver_user_id,
    request_id: record.id,
    type: 'mission_assigned',
    title: `Missão atribuída ao Carro ${car.number}`,
    body: `${record.proof} — ${record.street}, ${record.number} - ${record.neighborhood}`,
  })
  
  return new Response('ok', { status: 200 })
})
```

### `update-car-status`

Atualiza `cars.operational_status` automaticamente quando missão é concluída/cancelada.

```typescript
// Trigger em request.status → completed | cancelled
// Muda car.operational_status → available
```

---

## Fluxo de dados — Realtime

```
[Motorista atualiza status] 
    → supabase.from('requests').update({status: 'on_the_way'})
    → PostgreSQL UPDATE
    → Supabase Realtime broadcast
    → [Mesa Central hook useRealtime] recebe evento
    → React Query invalidate('requests')
    → UI atualiza sem refresh
    → [Líder de Mesa hook useRealtime] recebe evento (se na tela de detalhe)
    → Badge de status atualiza
```

```
[GPS do motorista]
    → LocationService.publishLocation()
    → supabase.from('car_locations').upsert(...)
    → PostgreSQL UPSERT
    → Supabase Realtime broadcast
    → [Mesa Central hook useCarLocations] recebe evento
    → Marcador no mapa move para nova posição
```

---

## Configuração de Realtime no Supabase

Supabase Realtime usa `postgres_changes` — requer que a tabela esteja na `publication`:

```sql
-- Adicionar tabelas ao Realtime
ALTER PUBLICATION supabase_realtime ADD TABLE requests;
ALTER PUBLICATION supabase_realtime ADD TABLE car_locations;
ALTER PUBLICATION supabase_realtime ADD TABLE request_comments;
ALTER PUBLICATION supabase_realtime ADD TABLE request_history;
ALTER PUBLICATION supabase_realtime ADD TABLE notifications;
ALTER PUBLICATION supabase_realtime ADD TABLE cars;
```

Canal React:
```typescript
const channel = supabase
  .channel('requests-changes')
  .on('postgres_changes', 
    { event: '*', schema: 'public', table: 'requests' },
    (payload) => handleUpdate(payload)
  )
  .subscribe()
```

Canal Flutter:
```dart
supabase.channel('requests-$requestId')
  .onPostgresChanges(
    event: PostgresChangeEvent.update,
    schema: 'public',
    table: 'requests',
    filter: PostgresChangeFilter(type: FilterType.eq, column: 'id', value: requestId),
    callback: (payload) => _handleStatusUpdate(payload),
  )
  .subscribe();
```
