# 003 — Gestão de Papéis e Usuários

## Contexto

Antes do evento, a Mesa Central precisa criar as contas de todos os participantes (líderes, motoristas, operadores) e atribuir papéis. Não há auto-cadastro.

## Objetivo

Criar interface para que `central_admin` gerencie usuários e atribua papéis antes do evento.

## Problema

Sem usuários criados e com papéis atribuídos, ninguém consegue usar o sistema.

## Escopo

- Tela web de listagem de usuários com papel e status
- Criação de usuário (email + senha temporária + papel)
- Edição de papel
- Inativar/reativar usuário
- Apenas `central_admin` tem acesso

## Fora do escopo

- Convite por email (usa senha definida manualmente)
- Reset de senha self-service
- Gestão de usuários pelo app mobile

## Regras de negócio

- RN-03.1: Apenas `central_admin` pode criar, editar e inativar usuários
- RN-03.2: Não é possível deletar usuário — apenas inativar (preservar rastreabilidade)
- RN-03.3: Papéis disponíveis: `central_admin`, `central_operator`, `table_leader`, `driver`
- RN-03.4: Cada usuário tem exatamente um papel
- RN-03.5: Ao inativar, usuário perde acesso (sessão invalidada na próxima requisição via RLS)
- RN-03.6: Admin não pode se auto-inativar

## Critérios de aceite

- [ ] Tela `/admin/users` lista todos os usuários com nome, email, papel e status
- [ ] Botão "Novo Usuário" abre modal com email, senha e seletor de papel
- [ ] Usuário criado aparece na lista imediatamente
- [ ] Pode editar papel de usuário existente
- [ ] Botão inativar solicita confirmação antes de executar
- [ ] Admin logado não vê opção de se inativar
- [ ] Rota `/admin/users` inacessível para papéis não-admin (redireciona para dashboard)

## Checklist técnico

- [ ] Criar `web/src/features/users/UsersPage.tsx`
- [ ] Criar `web/src/features/users/useUsers.ts` com queries e mutations
- [ ] Criar usuário via `supabase.auth.admin.createUser()` (requer `service_role` em Edge Function)
- [ ] Edge Function `create-user`: recebe `{email, password, role}`, cria em auth + insere em `user_roles`
- [ ] Editar papel: `UPDATE user_roles SET role = ? WHERE user_id = ?`
- [ ] Inativar: `supabase.auth.admin.updateUserById(id, {ban_duration: 'none'})` ou soft delete em tabela auxiliar

## Riscos

- Criar usuário via `service_role` direto no client expõe chave — deve ir via Edge Function
- `ban_duration` no Supabase Auth é a forma de inativar — verificar API atual

## Observações para code review

- Nunca expor `SUPABASE_SERVICE_ROLE_KEY` no cliente React — apenas em Edge Functions
- Feedback de erro claro quando email já existe (`User already registered`)
