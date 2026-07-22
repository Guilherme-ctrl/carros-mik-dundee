# 011 — Localização em Tempo Real

## Contexto

A Mesa Central precisa ver onde cada carro está para decidir qual está mais próximo do destino de uma solicitação. A posição dos carros é transmitida pelo app Flutter do motorista em background.

## Objetivo

Implementar transmissão de GPS do app mobile para o Supabase e visualização dos marcadores no mapa da Mesa Central em tempo real.

## Problema

Sem localização em tempo real, a Mesa Central recorre a memória ou ligações para saber onde cada carro está — o principal problema que o sistema resolve.

## Escopo

- `LocationService` no Flutter: transmissão periódica de GPS a cada 10 segundos
- Permissão de localização solicitada ao motorista
- UPSERT em `car_locations` (última posição por carro)
- Mapa na Mesa Central com marcadores por carro
- Indicador de "sem sinal" para carros sem posição recente
- Parar transmissão ao fazer logout

## Fora do escopo

- Histórico de rota (replay de trajetória)
- Localização em background quando app está fechado (não suportado sem FCM)
- Navegação turn-by-turn no app do motorista

## Regras de negócio

- RN-11.1: GPS transmitido a cada 10 segundos quando app aberto
- RN-11.2: UPSERT por `car_id` — apenas última posição salva (evitar crescimento do banco)
- RN-11.3: Mesa Central vê marcadores de todos os carros com posição salva
- RN-11.4: Carro sem posição há > 2 minutos exibe marcador cinza com ícone "sem sinal"
- RN-11.5: Transmissão para quando motorista faz logout
- RN-11.6: Solicitar permissão de localização com explicação contextual ("Para que a Mesa Central saiba onde você está")

## Critérios de aceite

- [ ] App Flutter solicita permissão de localização no primeiro uso
- [ ] Posição transmitida a cada 10 segundos com app aberto
- [ ] Marcador do carro move no mapa da Mesa Central em < 15 segundos
- [ ] Ao fazer logout: transmissão para
- [ ] Carro sem posição recente (> 2 min): marcador cinza no mapa
- [ ] Permissão negada: tela de missões funciona mas exibe aviso "Localização desativada — Mesa Central não consegue ver sua posição"
- [ ] Latitude e longitude corretas (verificar com Maps aberto lado a lado)
- [ ] `recorded_at` salvo em UTC, exibido em GMT-3 no tooltip do marcador

## Checklist técnico

### Flutter

- [ ] Adicionar `geolocator` ao `pubspec.yaml`
- [ ] Configurar permissões: `android/app/src/main/AndroidManifest.xml` (ACCESS_FINE_LOCATION) e `ios/Runner/Info.plist` (NSLocationWhenInUseUsageDescription)
- [ ] Criar `LocationService` em `core/services/location_service.dart`
  - `startTracking(carId)`: `Timer.periodic(10s, publishLocation)`
  - `stopTracking()`: cancela timer
  - `publishLocation()`: `geolocator.getCurrentPosition()` → `supabase.from('car_locations').upsert(..., onConflict: 'car_id')`
- [ ] Criar `LocationModule` e use cases: `StartLocationTracking`, `StopLocationTracking`
- [ ] Iniciar tracking após login bem-sucedido do motorista
- [ ] Parar tracking no `SignOut` use case
- [ ] Tratar `PermissionDenied`: exibir banner na `MissionsPage`

### React

- [ ] Hook `useCarLocations` que busca posições iniciais e assina Realtime em `car_locations`
- [ ] Atualizar marcador no mapa ao receber evento Realtime
- [ ] `CarMarker` com tooltip mostrando: número do carro, status, última atualização
- [ ] Lógica "sem sinal": `now() - recorded_at > 120s` → marcador cinza
- [ ] Criar `supabase/migrations/007_create_car_locations.sql` com UNIQUE(car_id) e RLS

## Riscos

- `geolocator` em Android pode ter issues de permissão em versões recentes (Android 12+) → testar em dispositivo físico
- Supabase free tier tem limite de 500 conexões simultâneas — 20 carros publicando a cada 10s não é problema
- Realtime de `car_locations` pode gerar 20 eventos/10s no browser da Mesa Central → otimizar com throttle no marcador

## Observações para code review

- `LocationService` deve ser singleton — não criar nova instância a cada rebuild
- UPSERT deve usar `onConflict: 'car_id'` para sobrescrever, não criar nova linha
- Não transmitir quando `accuracy > 50m` (GPS impreciso) — filtrar no `LocationService`
