# Tasks — 019 Push Notifications Reais

## Firebase / Configuração inicial

- [ ] **T19.1** Criar projeto Firebase (ou usar existente) e habilitar FCM; anotar `FIREBASE_PROJECT_ID`
- [ ] **T19.2** Fazer upload da chave APNs (`AuthKey_K44R29RA89.p8`) no Firebase Console → Project Settings → Cloud Messaging → Apple app (informar Key ID e Team ID)
- [ ] **T19.3** Criar service account Firebase com papel `Firebase Cloud Messaging Admin`; exportar JSON de credenciais
- [ ] **T19.4** Adicionar secrets ao Supabase: `FIREBASE_PROJECT_ID`, `FIREBASE_CLIENT_EMAIL`, `FIREBASE_PRIVATE_KEY`
- [ ] **T19.5** Baixar `google-services.json` (Android) e `GoogleService-Info.plist` (iOS) do Firebase Console

## Supabase

- [ ] **T19.6** Criar migration `XXX_add_push_token_to_profiles.sql` com coluna `push_token text` em `profiles` (nullable)
- [ ] **T19.7** Estender `supabase/functions/on-request-assigned/index.ts`:
  - Buscar `push_token` do `driver_user_id` em `profiles`
  - Gerar access token OAuth2 via service account (JWT HS256 → troca por Bearer token Google)
  - Chamar `POST https://fcm.googleapis.com/v1/projects/{id}/messages:send` com payload da missão
  - Logar erro e retornar `200` mesmo se push falhar
- [ ] **T19.8** Testar Edge Function localmente com `supabase functions serve` e token FCM de dispositivo de teste

## Flutter

- [ ] **T19.9** Adicionar `firebase_core: ^3.x` e `firebase_messaging: ^15.x` ao `pubspec.yaml`
- [ ] **T19.10** Adicionar `google-services.json` em `android/app/` e `GoogleService-Info.plist` em `ios/Runner/`
- [ ] **T19.11** Inicializar Firebase em `main.dart`: `await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`
- [ ] **T19.12** Criar use case `UpdatePushToken` em `features/auth/domain/` que faz UPSERT em `profiles.push_token`
- [ ] **T19.13** Chamar `UpdatePushToken` após login e após `onTokenRefresh` do `firebase_messaging`
- [ ] **T19.14** Solicitar permissão de notificação na primeira abertura após login (`messaging.requestPermission()`)
- [ ] **T19.15** Handler de background (função top-level): `FirebaseMessaging.onBackgroundMessage` → ao tocar, navegar para `/missions/{request_id}` via `go_router`
- [ ] **T19.16** Handler de foreground: ignorar banner push (local notification do spec 012 já cobre)
- [ ] **T19.17** Configurar `AndroidManifest.xml` com `<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>` e canal FCM de alta prioridade
- [ ] **T19.18** Configurar `Info.plist` com `UIBackgroundModes: [remote-notification]` e `FirebaseAppDelegateProxyEnabled: NO` se necessário

## Testes manuais

- [ ] **T19.19** Testar push com app fechado no Android: atribuir missão → push chega em < 10 s → toque abre missão correta
- [ ] **T19.20** Testar push com app fechado no iOS: mesmo fluxo do T19.19
- [ ] **T19.21** Testar token inválido: apagar `push_token` no banco → atribuir missão → despacho completa sem erro
- [ ] **T19.22** Testar renovação automática de token: desinstalar/reinstalar app → novo token salvo no banco
