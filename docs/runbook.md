# Runbook — Carros Mik Dundee

## Checklist pré-evento (executar 1-2h antes)

### Infraestrutura

- [ ] Painel Supabase acessível e projeto no ar
- [ ] URL da aplicação web abre sem erro no browser
- [ ] Edge Functions respondendo (testar via painel Functions → Invoke)

### Usuários e dados

- [ ] Todos os líderes cadastrados e com login testado
- [ ] Todos os carros cadastrados com pilotos e copilotos
- [ ] Todos os motoristas com APK instalado e login efetuado
- [ ] Operadores da Mesa Central com login testado

### Teste rápido de missão

1. Abrir app no celular do motorista → confirmar tela de missões
2. Criar solicitação de teste como líder na web → confirmar aparece no dashboard
3. Atribuir carro à solicitação de teste → confirmar que motorista vê no app
4. Motorista toca "Iniciar" → confirmar status muda no dashboard
5. Motorista toca "Concluir" → confirmar missão encerrada e carro liberado
6. Verificar GPS: marcador do carro no mapa atualiza em < 15s

### Fallback (se sistema falhar)

- WhatsApp continua como canal de comunicação de emergência
- Contato técnico: ________________ (preencher antes do evento)

---

## Diagnósticos de problemas comuns

### GPS não aparece no mapa

1. Verificar que motorista está logado e app está aberto (não minimizado)
2. No celular: verificar permissão de localização → Configurações → App → Localização → "Enquanto usa"
3. Verificar conexão 4G do motorista
4. Forçar fechar e reabrir o app
5. No mapa: verificar que o carro não está em "sem sinal" (marcador cinza) — posição pode estar desatualizada

### Missão não aparece no app do motorista

1. Verificar que carro foi atribuído corretamente (status `car_assigned` no dashboard)
2. Verificar que `driver_user_id` do carro está configurado para o usuário do motorista
3. Fechar e reabrir o app do motorista
4. No Supabase: verificar tabela `requests` e `notifications` para o `user_id` do motorista

### Não consigo atribuir carro (botão desabilitado ou erro)

1. Verificar status do carro: deve ser `available`
2. Verificar se outro operador já atribuiu o mesmo carro simultaneamente
3. Verificar conexão de internet do operador da Mesa Central
4. Tentar outro carro disponível

### Solicitação criada não aparece no dashboard

1. Verificar que líder está autenticado corretamente
2. Verificar RLS: líder precisa de `leader_user_id` configurado na solicitação
3. Recarregar o dashboard (F5)
4. Verificar no Supabase: tabela `requests` → filtrar por `created_at` DESC

### Edge Function falhou (missão atribuída mas motorista não recebeu notificação)

1. Acessar painel Supabase → Functions → `on-request-assigned` → Logs
2. Verificar se `driver_user_id` está configurado no carro
3. Verificar tabela `notifications` — a notificação foi criada no banco?
4. Forçar fechar e reabrir app do motorista (vai buscar missões ao iniciar)

### App crasha ao abrir

1. Verificar conexão com internet
2. Limpar dados do app (Configurações → Armazenamento → Limpar dados)
3. Reinstalar APK

---

## Acesso ao painel Supabase em emergência

- URL: [url do projeto Supabase]
- Login: [email do admin]
- Tabelas relevantes: `requests`, `cars`, `car_locations`, `notifications`
- Logs de Edge Functions: Functions → [nome da function] → Logs

---

## Escalonamento

| Problema | Quem contatar |
|---------|---------------|
| Sistema fora do ar | Responsável técnico |
| Usuário não consegue logar | Operador da Mesa Central |
| GPS não funciona em device específico | Trocar device ou operar sem GPS |
| WhatsApp como fallback | Grupo de WhatsApp da coordenação |
