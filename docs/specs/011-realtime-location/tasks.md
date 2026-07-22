# Tasks — 011 Localização em Tempo Real

## Flutter

- [x] **T11.1** Criar `supabase/migrations/007_create_car_locations.sql` com UNIQUE(car_id) e RLS
- [x] **T11.2** Adicionar `geolocator` ao `mobile/pubspec.yaml`
- [x] **T11.3** Configurar `ACCESS_FINE_LOCATION` no `AndroidManifest.xml`
- [x] **T11.4** Configurar `NSLocationWhenInUseUsageDescription` no `Info.plist`
- [x] **T11.5** Criar `mobile/lib/core/services/location_service.dart` como singleton com `startTracking(carId)` e `stopTracking()`
- [x] **T11.6** Implementar `publishLocation()` com UPSERT em `car_locations` com `onConflict: 'car_id'`
- [x] **T11.7** Filtrar publicações com `accuracy > 50m` (GPS impreciso)
- [x] **T11.8** Criar `LocationModule` com `StartLocationTracking` e `StopLocationTracking` use cases
- [x] **T11.9** Chamar `StartLocationTracking` após login bem-sucedido do motorista
- [x] **T11.10** Chamar `StopLocationTracking` no `SignOut`
- [x] **T11.11** Solicitar permissão de localização com diálogo contextual
- [x] **T11.12** Tratar `PermissionDenied`: exibir `LocationDisabledBanner` na `MissionsPage`

## React

- [x] **T11.13** Criar `web/src/features/dashboard/useCarLocations.ts` com query inicial + Realtime
- [x] **T11.14** Atualizar posição de marcador no mapa ao receber evento Realtime em `car_locations`
- [x] **T11.15** Lógica "sem sinal": comparar `recorded_at` com `Date.now() - 120000ms`
- [x] **T11.16** Atualizar `CarMarker.tsx` com tooltip: número, status, última atualização em GMT-3
- [x] **T11.17** Marcador cinza para carros sem sinal

## Teste

- [ ] **T11.18** Testar em device físico Android: permissão → GPS ativo → posição no mapa
- [ ] **T11.19** Mover fisicamente com o device → verificar marcador muda no mapa
- [ ] **T11.20** Fazer logout → verificar que transmissão para (posição congela no mapa)
