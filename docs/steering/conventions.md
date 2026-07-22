# Steering — Convenções

## Nomenclatura geral

- Idioma do código: **inglês** (variáveis, funções, classes, tabelas)
- Idioma dos textos na UI: **português do Brasil**
- Idioma desta documentação: **português do Brasil**

---

## Flutter — Convenções Dart

### Estrutura por feature

Cada feature tem seus próprios `domain/`, `data/`, `presentation/` e um `<feature>_module.dart`.

### Entidades

- Herdam `Equatable`
- Imutáveis (todos os campos `final`)
- Sem lógica de serialização — isso fica nos Models

```dart
class Mission extends Equatable {
  final String id;
  final String requestId;
  final MissionStatus status;
  final DateTime assignedAt;

  const Mission({...});

  @override
  List<Object?> get props => [id, requestId, status, assignedAt];
}
```

### Models

- Herdam da entidade
- Implementam `fromJson(Map<String, dynamic>)` e `toJson()`

```dart
class MissionModel extends Mission {
  factory MissionModel.fromJson(Map<String, dynamic> json) => MissionModel(
    id: json['id'] as String,
    ...
  );
}
```

### Repositories

- Interface abstrata em `domain/repositories/`
- Retornam `Either<Failure, T>` via `dartz`
- Implementação concreta em `data/repositories/`

### Use Cases

- Um use case por arquivo
- `call()` como método principal com `Params`

```dart
class GetMyMissions implements UseCase<List<Mission>, NoParams> {
  @override
  Future<Either<Failure, List<Mission>>> call(NoParams params) => ...
}
```

### Cubits

- Um Cubit por feature principal
- States com `Equatable`: `Initial`, `Loading`, `Success`, `Error`
- Nome: `MissionsCubit`, `LocationCubit`, etc.

### Nomenclatura de arquivos (Flutter)

| Tipo | Padrão |
|------|--------|
| Entidade | `mission.dart` |
| Model | `mission_model.dart` |
| Repository interface | `missions_repository.dart` |
| Repository impl | `missions_repository_impl.dart` |
| Datasource | `missions_datasource.dart` |
| Use case | `get_my_missions.dart` |
| Cubit | `missions_cubit.dart` |
| State | `missions_state.dart` |
| Page | `missions_page.dart` |
| Module | `missions_module.dart` |

### Supabase client no Flutter

Acessar via `Supabase.instance.client` — não injetar como dependency pois é singleton global.

```dart
final supabase = Supabase.instance.client;
final response = await supabase
    .from('requests')
    .select()
    .eq('assigned_car_id', carId);
```

### Erros

```dart
// Failure base
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);
}

class SupabaseFailure extends Failure { ... }
class NetworkFailure extends Failure { ... }
class NotFoundFailure extends Failure { ... }
class UnauthorizedFailure extends Failure { ... }
```

---

## React — Convenções TypeScript

### Componentes

- Functional components com `export function`
- Props tipadas com `interface Props {}`
- Nomear arquivo igual ao componente: `StatusBadge.tsx`

### Hooks

- `use` prefix: `useRequests`, `useRealtime`, `useCars`
- TanStack Query para server state
- Zustand para UI state global (user session, filtros ativos)

### Tipagem

```typescript
// types/index.ts
export type RequestStatus =
  | 'open'
  | 'under_review'
  | 'car_assigned'
  | 'on_the_way'
  | 'on_site'
  | 'returning'
  | 'completed'
  | 'cancelled';

export interface Request {
  id: string;
  proof: string;
  stage: string;
  leader_id: string;
  street: string;
  number: string;
  neighborhood: string;
  objective: string;
  maps_link?: string;
  notes?: string;
  status: RequestStatus;
  assigned_car_id?: string;
  created_at: string;
}
```

### Realtime

Hook `useRealtime<T>` reutilizável:

```typescript
function useRealtime<T>(table: string, onUpdate: (payload: T) => void) {
  useEffect(() => {
    const channel = supabase
      .channel(`realtime-${table}`)
      .on('postgres_changes', { event: '*', schema: 'public', table }, onUpdate)
      .subscribe();
    return () => { supabase.removeChannel(channel); };
  }, [table]);
}
```

---

## Supabase — Convenções SQL

### Tabelas

- `snake_case` sempre
- Chave primária: `id UUID DEFAULT gen_random_uuid() PRIMARY KEY`
- Timestamps: `created_at TIMESTAMPTZ DEFAULT now()`, `updated_at TIMESTAMPTZ`
- Soft delete via `deleted_at TIMESTAMPTZ NULL` quando necessário

### RLS

- Toda tabela com dados sensíveis tem RLS ativado
- Políticas nomeadas descritivamente: `leaders_select_authenticated`, `requests_insert_leader`

### Migrations

- Um arquivo por entidade criada
- Numeradas sequencialmente: `001_`, `002_`, etc.
- Idempotentes onde possível (`CREATE TABLE IF NOT EXISTS`)

---

## Datas e horários

- Banco armazena em UTC (`TIMESTAMPTZ`)
- Frontend exibe em GMT-3 (`America/Sao_Paulo`)
- Flutter: `intl` com `pt_BR`
- React: `date-fns` com `ptBR` locale

```typescript
import { format } from 'date-fns';
import { ptBR } from 'date-fns/locale';

format(new Date(request.created_at), "dd/MM HH:mm", { locale: ptBR })
```

---

## Status de missão — valores no banco

Sempre em inglês, snake_case:

```
open | under_review | car_assigned | on_the_way | on_site | returning | completed | cancelled
```

---

## Commits

- Mensagens em português, imperativo: "Adiciona autenticação Supabase", "Corrige GPS em background"
- Prefixos: `feat:`, `fix:`, `chore:`, `docs:`, `refactor:`

---

## Sem comentários desnecessários

Comentários apenas quando o **por quê** não é óbvio. Não comentar o que o código já diz.
