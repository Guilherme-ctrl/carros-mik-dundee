# Tasks — 017 Release de Produção

## Supabase

- [ ] **T17.1** Criar projeto Supabase de produção (não reusar dev)
- [ ] **T17.2** Aplicar migrations: `supabase db push --db-url <prod-url>`
- [ ] **T17.3** Deploy de Edge Functions: `supabase functions deploy --project-ref <prod-ref>`
- [ ] **T17.4** Configurar Database Webhooks para `on-request-assigned` e `on-status-updated`
- [ ] **T17.5** Verificar RLS ativo: `SELECT tablename, rowsecurity FROM pg_tables WHERE schemaname = 'public'`
- [ ] **T17.6** Habilitar Realtime nas tabelas necessárias via painel Supabase

## React

- [ ] **T17.7** Configurar projeto na Vercel com variáveis de ambiente de produção
- [ ] **T17.8** Executar `npm run build` e verificar que não há erros ou warnings críticos
- [ ] **T17.9** Verificar CORS no Supabase para o domínio da Vercel
- [ ] **T17.10** Testar login no domínio de produção
- [ ] **T17.11** Testar criação de solicitação na URL de produção

## Flutter — iOS (TestFlight)

- [ ] **T17.12** Configurar Bundle ID, certificados e provisioning profile no Apple Developer
- [ ] **T17.13** Executar `flutter build ipa` com variáveis de produção
- [ ] **T17.14** Fazer upload do `.ipa` para App Store Connect (Xcode Organizer ou `xcrun altool`)
- [ ] **T17.15** Adicionar testadores no TestFlight e aguardar Beta App Review (até 24h)
- [ ] **T17.16** Confirmar que todos os testadores iOS aceitaram convite e instalaram o app
- [ ] **T17.17** Testar login em cada dispositivo iOS com usuário real
- [ ] **T17.18** Testar GPS em cada dispositivo iOS (verificar se marcador aparece no mapa web)

## Flutter — Android (Firebase App Tester)

- [ ] **T17.19** Criar app no Firebase Console e adicionar `google-services.json` ao projeto Flutter
- [ ] **T17.20** Executar `flutter build apk` com variáveis de produção
- [ ] **T17.21** Fazer upload do APK no Firebase App Distribution
- [ ] **T17.22** Adicionar testadores Android (emails) e enviar convite
- [ ] **T17.23** Confirmar que todos os testadores Android instalaram via Firebase App Tester
- [ ] **T17.24** Testar login em cada dispositivo Android com usuário real
- [ ] **T17.25** Testar GPS em cada dispositivo Android (verificar se marcador aparece no mapa web)

## Dados

- [ ] **T17.16** Cadastrar todos os líderes no sistema de produção
- [ ] **T17.17** Cadastrar todos os carros com dados reais (pilotos, telefones)
- [ ] **T17.18** Criar contas para todos os participantes
- [ ] **T17.19** Fazer backup do `seed.sql` com dados de produção

## Teste de fumaça (D-1 antes do evento)

- [ ] **T17.26** Executar checklist completo do `docs/runbook.md`
- [ ] **T17.27** Simular missão completa: abertura → atribuição → A caminho → No local → Concluída
- [ ] **T17.28** Testar WhatsApp share em cada plataforma (iOS e Android)
- [ ] **T17.29** Verificar GPS em device real circulando pela cidade
