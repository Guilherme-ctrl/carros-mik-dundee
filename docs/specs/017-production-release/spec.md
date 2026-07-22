# 017 — Release de Produção

## Contexto

O sistema precisa estar operacional para o dia da gincana. Esta story cobre o processo de deploy e validação final antes do evento.

## Objetivo

Deploy de produção do app Flutter e da aplicação React, com Supabase em produção configurado e validado.

## Problema

Uma configuração incorreta de produção (CORS, RLS, variáveis de ambiente, keys) pode tornar o sistema inutilizável no dia do evento.

## Escopo

- Deploy do React na Vercel
- Build do Flutter para iOS (TestFlight) e Android (Firebase App Tester)
- Supabase em produção com migrations e seed aplicados
- Edge Functions deployadas
- Variáveis de ambiente de produção configuradas
- Teste de fumaça pré-evento

## Fora do escopo

- Publicação nas lojas (App Store / Google Play)
- CI/CD automatizado
- Blue-green deployment

## Regras de negócio

- RN-17.1: App testado e instalado nos dispositivos reais dos motoristas antes do evento (iOS via TestFlight, Android via Firebase App Tester)
- RN-17.2: Todos os motoristas com app instalado e login efetuado com pelo menos 2 horas de antecedência
- RN-17.3: Checklist pré-evento (story 016) executado 1 hora antes do início
- RN-17.4: Supabase produção tem chaves diferentes do ambiente de desenvolvimento

## Critérios de aceite

- [ ] URL da aplicação web acessível publicamente (HTTPS)
- [ ] Build iOS disponível no TestFlight e instalável nos dispositivos iOS dos motoristas
- [ ] Build Android disponível no Firebase App Tester e instalável nos dispositivos Android dos motoristas
- [ ] Login funciona com usuários de produção
- [ ] Solicitação criada no web aparece no mobile em < 3 segundos
- [ ] GPS transmitido aparece no mapa em < 15 segundos
- [ ] Edge Functions respondendo normalmente
- [ ] Banco de produção com dados reais (líderes e carros cadastrados)
- [ ] CORS configurado para o domínio de produção

## Checklist técnico

### Supabase Produção

- [ ] Criar projeto Supabase de produção separado do dev
- [ ] Aplicar todas as migrations: `supabase db push`
- [ ] Deploy de Edge Functions: `supabase functions deploy`
- [ ] Configurar Database Webhooks em produção
- [ ] Verificar RLS ativo em todas as tabelas
- [ ] Habilitar Realtime nas tabelas necessárias

### React — Deploy Vercel

- [ ] Criar projeto na Vercel conectado ao repositório
- [ ] Configurar variáveis de ambiente: `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`, `VITE_GOOGLE_MAPS_API_KEY`
- [ ] `npm run build` sem erros
- [ ] Verificar que build de produção não expõe `.env`
- [ ] Configurar domínio customizado (opcional)

### Flutter — Build iOS (TestFlight)

- [ ] Configurar Bundle ID e provisioning profile no Apple Developer
- [ ] `flutter build ipa --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=... --dart-define=GOOGLE_MAPS_API_KEY=...`
- [ ] Upload do `.ipa` via Xcode Organizer ou `xcrun altool` para App Store Connect
- [ ] Adicionar testadores no TestFlight (via email ou link público)
- [ ] Testadores aceitam convite e instalam via app TestFlight
- [ ] Testar login com usuário motorista real em cada dispositivo iOS

### Flutter — Build Android (Firebase App Tester)

- [ ] Criar app no Firebase Console e adicionar `google-services.json`
- [ ] `flutter build apk --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=... --dart-define=GOOGLE_MAPS_API_KEY=...`
- [ ] Upload do APK no Firebase App Distribution
- [ ] Adicionar testadores (email) e enviar convite
- [ ] Testadores instalam o app via Firebase App Tester
- [ ] Testar login com usuário motorista real em cada dispositivo Android

### Dados de produção

- [ ] Cadastrar todos os líderes de mesa
- [ ] Cadastrar todos os carros com pilotos e copilotos
- [ ] Criar contas de usuário para todos os motoristas
- [ ] Criar contas de usuário para todos os líderes (se tiverem login próprio)
- [ ] Criar contas dos operadores da Mesa Central
- [ ] Testar que todos conseguem fazer login

### Teste de fumaça

- [ ] Líder abre solicitação → aparece no painel da Mesa Central
- [ ] Mesa Central atribui carro → motorista vê missão no app
- [ ] Motorista atualiza status → líder e Mesa Central veem mudança
- [ ] GPS do motorista aparece no mapa
- [ ] WhatsApp share funciona

## Riscos

- Google Maps API Key com domínio não configurado → requests bloqueadas → testar no domínio final
- APK não compatível com dispositivos Android antigos (< Android 8) → testar nos devices reais antes de distribuir
- TestFlight: revisão Beta App Review pode levar até 24h — submeter com antecedência
- Firebase App Tester: testadores precisam aceitar convite por email antes de instalar
- Supabase free tier tem 500MB de storage e 50k auth emails — dentro dos limites para o evento

## Observações para code review

- Nunca compartilhar `service_role` key com ninguém — apenas em Edge Functions via env var
- Fazer backup do `seed.sql` de produção com os dados cadastrados antes do evento
