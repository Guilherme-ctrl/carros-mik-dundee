# Architecture — `mobile/`

> Reverse-engineered artifact. Scope: `mobile/` Flutter package. First RE pass, 2026-07-20.

## System Overview

`mobile/` is a **single Flutter application package** (`carros_mik_dundee`) for drivers/car teams. It is a thin, real-time client over a **Supabase** backend (Postgres + Auth + Realtime + Edge Functions) with **Firebase Cloud Messaging** for push and **Sentry** for observability. The app owns no server of its own — all persistence and business rules that cross cars/users live in the backend; the app orchestrates field workflows and renders live state.

## Architectural Style

**Clean Architecture + feature-first modular monolith (client-side).**

- **Clean Architecture** — each feature is split into three strict layers: `data → domain → presentation`, with dependencies pointing inward. Domain declares abstract repositories; data implements them; presentation drives use-cases.
- **Feature-first** — code is organized by business feature (`auth`, `missions`, `location`, `notifications`), each a self-contained module, over cross-cutting `core/` and `shared/`.
- **Modular monolith** — `flutter_modular` provides DI and routing; features mount as route modules under a root `AppModule`.
- **Functional error boundary** — every use-case returns `Either<Failure, T>` (`dartz`), with typed `Failure` subclasses.

Evidence: uniform `data/`, `domain/`, `presentation/` folders across all four features; `flutter_bloc` Cubits in presentation; abstract repos in `domain/repositories`, implementations in `data/repositories`; `Supabase.instance.client` reached only from remote datasources.

## Layered Dependency Rule

```
presentation (Cubit / Pages / Widgets)
      │  calls
      ▼
domain (UseCases → abstract Repository → Entities)
      ▲  implemented by
      │
data (Repository impl → Remote Datasource → Supabase client)
```

Presentation never touches Supabase directly; it flows through use-cases and the repository abstraction.

## Module / Component Relationships

```mermaid
graph TD
    App[AppWidget / AppModule<br/>flutter_modular root] --> Auth[AuthModule /auth]
    App --> Missions[MissionsModule /missions]
    App --> Notif[NotificationsModule /notifications<br/>bound globally in AppModule]
    App --> Loc[LocationModule]

    App -. global singletons .-> Core[core/services<br/>LocationService, LocalNotificationService]

    Auth --> Supa[(Supabase<br/>Auth · Postgres · Realtime · Functions)]
    Missions --> Supa
    Notif --> Supa
    Loc --> Core
    Loc --> Supa

    Auth --> FCM[Firebase Cloud Messaging]
    Notif --> FCM
    App --> Sentry[Sentry]

    subgraph Shared
      Fmt[shared/format_request_for_whatsapp]
      WA[shared/whatsapp_share_button]
    end
    Missions --> Shared
    Shared --> URL[url_launcher → WhatsApp]
```

Text fallback: `AppModule` (root) redirects `/` → `/auth/splash`, mounts `AuthModule`, `MissionsModule`, `NotificationsModule` as route modules, and binds `LocationService`, `Start/StopLocationTracking`, `LocalNotificationService`, and the full Notifications chain as global singletons (so the missions page badge can reach the notifications cubit). All four features reach the same Supabase instance through their remote datasources. Auth and Notifications integrate FCM; Missions uses the shared WhatsApp helpers which call `url_launcher`.

## Data Flow

1. **Inbound (reads):** Supabase Postgres tables → PostgREST `.from()` selects in remote datasources → repository impl maps rows to entities → use-case returns `Either<Failure, Entity>` → Cubit emits state → widgets render.
2. **Real-time:** Supabase Realtime channels push change events → datasource re-fetches (missions) or emits row (comments, notifications) → Cubit refreshes.
3. **Outbound (writes):** Cubit → use-case → repository impl → datasource performs `.update()` / `.insert()` / `.rpc()` / `functions.invoke()`.
4. **Push:** FCM token → registered into `push_tokens`; incoming push tap → deep-link to `/missions/`.
5. **GPS:** `LocationService` (geolocator) → `StartLocationTracking` → periodic `upsert_car_location` RPC.

## Key Design Decisions

- **Backend-owned business rules.** Cross-entity operations (outcome=found + status=completed + car release + history) are done atomically in the `set-mission-outcome` **edge function**, not client-side, avoiding partial-update races.
- **Compile-time config via `--dart-define`.** Keeps secrets out of the repo (except Firebase config keys in `firebase_options.dart`, standard FlutterFire practice).
- **Realtime + FCM redundancy.** Realtime keeps state live; FCM only wakes/deep-links. The FCM background handler is intentionally a no-op that relies on Realtime resync.
- **Typed enums mirroring DB string values** for status/outcome, keeping client and DB vocabularies aligned.
- **Global Notifications singleton** so the unread badge on the missions page shares one cubit.

## Interaction Diagrams

### 1. Driver Sign-In, Role/Car Resolution, Duty Start

```mermaid
sequenceDiagram
    participant U as Driver
    participant Login as Login/Splash (Auth)
    participant AuthDS as auth_remote_datasource
    participant Supa as Supabase Auth/Postgres
    participant FCM as Firebase Messaging
    participant Loc as StartLocationTracking

    U->>Login: enter email/password
    Login->>AuthDS: signInWithPassword
    AuthDS->>Supa: auth.signInWithPassword
    Supa-->>AuthDS: session/user
    AuthDS->>Supa: user_roles.select(role).eq(user_id).maybeSingle()
    alt no role row
        Supa-->>AuthDS: null
        AuthDS-->>Login: Failure "Acesso não configurado"
    else role present
        Supa-->>AuthDS: role
        AuthDS->>FCM: getToken()
        FCM-->>AuthDS: fcm token
        AuthDS->>Supa: push_tokens.upsert(user_id, push_token, updated_at)
        Login->>Loc: start tracking
        Loc->>Supa: cars.select(id,driver_user_id).eq(driver_user_id).maybeSingle()
        Loc->>Supa: debug_auth_uid() (DEBUG rpc — see quality assessment)
        loop periodic
            Loc->>Supa: upsert_car_location(car_id, lat, lng, accuracy, recorded_at)
        end
    end
```

### 2. Working a Mission (list, status, comments, share)

```mermaid
sequenceDiagram
    participant U as Driver
    participant MPage as MissionsPage
    participant MCubit as MissionsCubit
    participant MDS as missions_remote_datasource
    participant Supa as Supabase
    participant WA as WhatsApp (url_launcher)

    MCubit->>MDS: loadMissions
    MDS->>Supa: requests.select('*, leaders(name,phone)').eq(assigned_car_id).order(created_at desc)
    Supa-->>MDS: rows
    MDS-->>MCubit: List<Mission>
    MCubit-->>MPage: MissionsLoaded

    Supa-->>MDS: Realtime channel driver-missions-<carId> (any change) → re-fetch
    MDS->>Supa: (re-select requests)

    U->>MPage: advance status
    MPage->>MCubit: updateStatus
    MCubit->>MDS: update_request_status(p_request_id, p_new_status)
    MDS->>Supa: rpc update_request_status

    U->>MPage: open comments
    MDS->>Supa: request_comments.select().eq(request_id).order(created_at asc).limit(50)
    Supa-->>MDS: Realtime channel comments-<requestId> (INSERT) → append
    U->>MPage: post comment
    MDS->>Supa: request_comments.insert(request_id, author_id, content)

    U->>MPage: share to WhatsApp
    MPage->>WA: url_launcher(formatRequestForWhatsapp(mission))
```

### 3. Closing a Mission (found / not_found)

```mermaid
sequenceDiagram
    participant U as Driver
    participant MCubit as MissionsCubit
    participant MDS as missions_remote_datasource
    participant Fn as set-mission-outcome (Edge Fn)
    participant Supa as Supabase Postgres

    alt outcome = found
        U->>MCubit: mark found
        MCubit->>MDS: setOutcomeFound
        MDS->>Fn: functions.invoke('set-mission-outcome')
        Fn->>Supa: (atomic) outcome=found + status=completed + release car + write history
        Fn-->>MDS: 200 OK
    else outcome = not_found
        U->>MCubit: mark not found
        MCubit->>MDS: setOutcomeNotFound
        MDS->>Supa: requests.update(outcome='not_found').eq(id)
    end
```

### 4. Notifications (push + in-app + deep-link)

```mermaid
sequenceDiagram
    participant FCM as Firebase Messaging
    participant App as AppWidget
    participant NCubit as NotificationsCubit
    participant NDS as notifications_remote_datasource
    participant Supa as Supabase
    participant Local as LocalNotificationService

    NCubit->>NDS: loadNotifications
    NDS->>Supa: notifications.select().eq(user_id).order(created_at desc).limit(50)
    Supa-->>NDS: rows (unread badge)

    Supa-->>NDS: Realtime notifications-mobile-<userId> (INSERT)
    NDS->>Local: show local notification
    NCubit-->>App: badge++

    FCM-->>App: onMessageOpenedApp / getInitialMessage
    App->>App: deep-link → /missions/
    App->>NDS: notifications.update(read_at).eq(id) (mark read)
```

## Improvement Opportunities

- Extract the duplicated `cars` lookup (present in both `missions_remote_datasource` and `StartLocationTracking`) into a single shared use-case/repository call.
- Remove the `debug_auth_uid()` RPC from the production tracking path.
- Introduce a real test layer at the use-case and cubit boundaries (currently zero effective coverage).
- Add a server-side column filter to the coarse `requests` realtime subscription if event volume becomes a concern (currently by-design, documented).
- Prune unused deps (`google_maps_flutter`, `flutter_secure_storage`) or wire them in.
