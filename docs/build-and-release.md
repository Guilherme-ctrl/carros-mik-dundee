# Build & Release — Carros Mik Dundee

Processo completo para gerar e publicar builds de produção do app mobile (iOS e Android).

---

## Pré-requisitos

| Ferramenta | Versão | Instalação |
|---|---|---|
| Flutter | 3.35.4 | `fvm use 3.35.4` |
| Xcode | 16+ | App Store |
| Android SDK | commandlinetools | `brew install --cask android-commandlinetools` |
| sentry-cli | latest | `brew install getsentry/tools/sentry-cli` |
| xcrun altool | (via Xcode) | — |

**Variáveis de ambiente necessárias (produção):**

```
SUPABASE_URL=https://fxsyskhljkxtyyghdkra.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZ4c3lza2hsamt4dHl5Z2hka3JhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODE2NTQzMzIsImV4cCI6MjA5NzIzMDMzMn0.pKBUeJf3ERhOsqgfZ_Dz1-ya4EMDfzjx2zgNs8PnNWI
GOOGLE_MAPS_API_KEY=AIzaSyCWCs8eUvE2rEikVqHb6OueMWXXOPJ37Ck
SENTRY_DSN=https://8d09b2a21ecfc07cf0a6f53adef9dad2@o4511577622708224.ingest.us.sentry.io/4511577638109184
```

> **Atenção:** `mobile/dart-define.local` e `web/.env.local` apontam para o ambiente **sandbox** (`wbltecjgbthahmhsgwah`). Nunca usar esses valores para builds de produção.

---

## iOS

### 1. Build do IPA

```bash
cd mobile

flutter build ipa \
  --obfuscate \
  --split-debug-info=./debug_info \
  --dart-define=SUPABASE_URL=<url> \
  --dart-define=SUPABASE_ANON_KEY=<key> \
  --dart-define=GOOGLE_MAPS_API_KEY=<key> \
  --dart-define=SENTRY_DSN=<dsn>
```

- `--obfuscate`: ofusca o Dart bytecode
- `--split-debug-info=./debug_info`: separa símbolos de debug (necessário para Sentry)
- Saída: `build/ios/ipa/carros_mik_dundee.ipa`
- Archive: `build/ios/archive/Runner.xcarchive`

**Configurações do projeto iOS:**
- Bundle ID: `com.mikdundee.carros`
- Team ID: `GK4645QJ37`
- Deployment Target: iOS 14.0

### 2. Upload dSYMs ao Sentry

```bash
sentry-cli --auth-token <SENTRY_AUTH_TOKEN> \
  debug-files upload \
  --org portal-solutions-b2 \
  --project flutter \
  --include-sources \
  build/ios/archive/Runner.xcarchive/dSYMs/ \
  debug_info/
```

- Org Sentry: `portal-solutions-b2`
- Project: `flutter`

### 3. Upload ao TestFlight

O arquivo `.p8` da App Store Connect API deve estar em:
```
~/.appstoreconnect/private_keys/AuthKey_K44R29RA89.p8
```

```bash
xcrun altool --upload-app \
  --type ios \
  -f build/ios/ipa/*.ipa \
  --apiKey K44R29RA89 \
  --apiIssuer cf7950fc-dea6-465f-aab9-328dd7311ec1
```

- Key ID: `K44R29RA89`
- Issuer ID: `cf7950fc-dea6-465f-aab9-328dd7311ec1`
- O processamento pela Apple leva ~5–15 minutos após o upload.

---

## Android

### Keystore

O keystore de release está em `mobile/android/app/mik-dundee-release.jks`.

| Campo | Valor |
|---|---|
| Alias | `mik-dundee` |
| Validade | 10.000 dias |
| Senha (store + key) | `MikDundee@2026` |

> O arquivo `.jks` **não está no git**. Faça backup seguro dele.

### 1. Build do AAB

```bash
cd mobile

GRADLE_USER_HOME=/tmp/gradle_mik \
ANDROID_KEYSTORE_PATH=/caminho/absoluto/para/mik-dundee-release.jks \
ANDROID_STORE_PASSWORD=MikDundee@2026 \
ANDROID_KEY_ALIAS=mik-dundee \
ANDROID_KEY_PASSWORD=MikDundee@2026 \
flutter build appbundle \
  --obfuscate \
  --split-debug-info=./debug_info_android \
  --dart-define=SUPABASE_URL=<url> \
  --dart-define=SUPABASE_ANON_KEY=<key> \
  --dart-define=GOOGLE_MAPS_API_KEY=<key> \
  --dart-define=SENTRY_DSN=<dsn>
```

- Saída: `build/app/outputs/bundle/release/app-release.aab`
- `ANDROID_KEYSTORE_PATH` deve ser **caminho absoluto** — Gradle resolve relativo ao módulo `app/`
- `GRADLE_USER_HOME` deve apontar para `/tmp` ou pasta fora do projeto (`~/.gradle` é symlink quebrado)
- `org.gradle.daemon=false` está em `gradle.properties` para evitar estado corrompido entre builds

### 2. Upload dSYMs ao Sentry

```bash
sentry-cli --auth-token <SENTRY_AUTH_TOKEN> \
  debug-files upload \
  --org portal-solutions-b2 \
  --project flutter \
  debug_info_android/
```

### 3. Upload ao Google Play (Teste Interno)

**Via UI (atual):** Acesse [Google Play Console](https://play.google.com/console) → Carros Mik Dundee → Testar e lançar → Teste interno → Criar nova versão → arraste o `.aab`.

**Package name:** `com.mikdundee.carros`

---

## Problemas conhecidos

### Disco cheio durante build
APFS snapshots do Time Machine consomem espaço invisível. Solução:
```bash
sudo tmutil thinlocalsnapshots / 99999999999 4
```

### NDK corrompido
Se o build Android falhar com `NDK did not have a source.properties file`:
```bash
rm -rf /opt/homebrew/share/android-commandlinetools/ndk/27.0.12077973
```
O Gradle faz novo download automaticamente.

### `.gradle` symlink quebrado
O symlink `~/.gradle` aponta para `/Volumes/dev/env/.gradle` (volume externo). Sempre use `GRADLE_USER_HOME` apontando para a pasta local `.gradle_home` dentro do projeto.

### AuthKey `.p8` não encontrado pelo altool
```bash
mkdir -p ~/.appstoreconnect/private_keys
cp AuthKey_K44R29RA89.p8 ~/.appstoreconnect/private_keys/
```

---

## CI/CD (GitHub Actions)

Os workflows estão em `mobile/.github/workflows/`:

| Arquivo | Trigger | O que faz |
|---|---|---|
| `deploy-ios.yml` | `workflow_dispatch` | Build IPA → dSYMs Sentry → TestFlight |
| `deploy-android.yml` | `workflow_dispatch` | Build AAB → dSYMs Sentry → Play Internal |

**Secrets necessários no repositório:**

```
SUPABASE_URL
SUPABASE_ANON_KEY
GOOGLE_MAPS_API_KEY
SENTRY_DSN
SENTRY_AUTH_TOKEN
APPLE_CERTIFICATE_BASE64        # .p12 em base64
APPLE_CERTIFICATE_PASSWORD
APPLE_PROVISIONING_PROFILE_BASE64
APPSTORE_API_PRIVATE_KEY        # conteúdo do .p8
KEYCHAIN_PASSWORD               # senha temporária para o keychain do CI
ANDROID_KEYSTORE_BASE64         # .jks em base64
ANDROID_STORE_PASSWORD
ANDROID_KEY_ALIAS
ANDROID_KEY_PASSWORD
GOOGLE_SERVICES_JSON_BASE64
GOOGLE_PLAY_SERVICE_ACCOUNT_JSON
```

Para gerar o base64 de um arquivo:
```bash
base64 -i arquivo.p12 | tr -d '\n'
```

---

## Identificadores de produção

| Item | Valor |
|---|---|
| Bundle ID (iOS/Android) | `com.mikdundee.carros` |
| Apple Team ID | `GK4645QJ37` |
| Supabase Project | `fxsyskhljkxtyyghdkra` |
| Supabase Anon Key (atual) | `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZ4c3lza2hsamt4dHl5Z2hka3JhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODE2NTQzMzIsImV4cCI6MjA5NzIzMDMzMn0.pKBUeJf3ERhOsqgfZ_Dz1-ya4EMDfzjx2zgNs8PnNWI` |
| Sentry Org | `portal-solutions-b2` |
| Sentry Project | `flutter` |
| Firebase Project | `mik-carros-9deb8` |
