# Tasks — 003 Gestão de Papéis

- [x] **T03.1** Criar `supabase/functions/create-user/index.ts` que recebe `{email, password, role}`, cria usuário em auth e insere em `user_roles` usando `service_role`
- [x] **T03.2** Criar `supabase/functions/update-user-role/index.ts` para editar papel
- [x] **T03.3** Criar `supabase/functions/deactivate-user/index.ts` para inativar (ban)
- [x] **T03.4** Criar `web/src/features/users/UsersPage.tsx` com tabela de usuários
- [x] **T03.5** Criar `web/src/features/users/useUsers.ts` com `getUsers`, `createUser`, `updateRole`, `deactivateUser`
- [x] **T03.6** Criar `CreateUserModal.tsx` com form email + senha + seletor de papel
- [x] **T03.7** Criar `EditRoleModal.tsx` com seletor de novo papel
- [x] **T03.8** Adicionar rota `/admin/users` protegida para `central_admin`
- [x] **T03.9** Exibir feedback de erro quando email já existe
- [x] **T03.10** Testar fluxo completo: criar usuário motorista → logar no Flutter → ver tela de missões
