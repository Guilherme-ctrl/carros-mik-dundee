# Tasks — 002 Autenticação

## Flutter

- [ ] **T02.1** Criar `mobile/lib/features/auth/` com estrutura `domain/data/presentation/auth_module.dart`
- [ ] **T02.2** Criar entidade `UserSession` em `domain/entities/` com `id`, `email`, `role`
- [ ] **T02.3** Criar `Failure` base e `AuthFailure`, `UnauthorizedFailure` em `core/errors/`
- [ ] **T02.4** Criar interface `AuthRepository` em `domain/repositories/`
- [ ] **T02.5** Criar use case `SignInWithEmail` em `domain/usecases/`
- [ ] **T02.6** Criar use case `SignOut` em `domain/usecases/`
- [ ] **T02.7** Criar use case `GetCurrentSession` em `domain/usecases/`
- [ ] **T02.8** Criar `AuthRemoteDatasource` em `data/datasources/` usando `Supabase.instance.client.auth`
- [ ] **T02.9** Criar `AuthRepositoryImpl` em `data/repositories/`
- [ ] **T02.10** Criar `AuthCubit` e `AuthState` (Initial, Loading, Authenticated, Unauthenticated, Error) em `presentation/cubit/`
- [ ] **T02.11** Criar `LoginPage` em `presentation/pages/` com form email + senha + loading indicator
- [ ] **T02.12** Criar `SplashPage` em `presentation/pages/` que verifica sessão ao iniciar e redireciona
- [ ] **T02.13** Configurar rotas em `AuthModule`: `/auth/login`, `/auth/splash`
- [ ] **T02.14** Adicionar `AuthModule` ao `AppModule` com redirect de `/` para `/auth/splash`

## React

- [ ] **T02.15** Criar `web/src/features/auth/LoginPage.tsx` com form e validação básica
- [ ] **T02.16** Criar `web/src/features/auth/useAuth.ts` com estado de sessão, signIn e signOut
- [ ] **T02.17** Criar `web/src/shared/components/ProtectedRoute.tsx`
- [ ] **T02.18** Criar `web/src/shared/components/RoleRoute.tsx` que redireciona por papel
- [ ] **T02.19** Configurar `AuthProvider` (Context ou Zustand) que persiste role e user
- [ ] **T02.20** Adicionar listener `onAuthStateChange` para sincronizar sessão entre abas
- [ ] **T02.21** Configurar React Router em `App.tsx` com rotas protegidas
- [ ] **T02.22** Testar: login como `central_operator` → vai para `/dashboard`; como `table_leader` → vai para `/requests`
