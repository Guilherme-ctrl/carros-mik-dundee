# 002 — Autenticação

## Contexto

O sistema tem três tipos de usuário (Líder de Mesa, Mesa Central, Motorista) com acesso em plataformas diferentes. Todos autenticam com email e senha. Não há auto-cadastro — usuários são criados pela Mesa Central antes do evento.

## Objetivo

Implementar login com email/senha via Supabase Auth em ambas as plataformas, com redirecionamento baseado em papel (role) após login.

## Problema

Sem autenticação, nenhuma outra feature pode ser protegida. O papel do usuário determina o que é exibido após o login.

## Escopo

- Tela de login no Flutter (motoristas)
- Tela de login no React (líderes e central)
- Sessão persistida após fechar e reabrir
- Redirecionamento pós-login baseado em role
- Logout

## Fora do escopo

- Magic link / OAuth
- Reset de senha (usa painel Supabase no MVP)
- Tela de "troca de senha" no primeiro login
- Multi-fator (MFA)

## Regras de negócio

- RN-02.1: Apenas usuários com email e senha previamente cadastrados podem entrar
- RN-02.2: O papel (role) é lido de `user_roles` após login bem-sucedido
- RN-02.3: Motorista (`driver`) → app Flutter → tela de missões
- RN-02.4: Líder (`table_leader`) → web → tela de nova solicitação / minhas solicitações
- RN-02.5: Operador Central (`central_operator` / `central_admin`) → web → dashboard principal
- RN-02.6: Se usuário não tiver role em `user_roles`, exibir erro "Usuário sem permissão configurada"
- RN-02.7: Token armazenado em `flutter_secure_storage` no mobile; `localStorage` via Supabase no web (padrão do SDK)

## Critérios de aceite

- [ ] Usuário com credenciais válidas faz login e é redirecionado para a tela correta por papel
- [ ] Usuário com credenciais inválidas vê mensagem de erro amigável ("Email ou senha incorretos")
- [ ] Ao fechar e reabrir o app, usuário continua logado (sessão persistida)
- [ ] Ao fechar e reabrir o browser (tab), usuário continua logado
- [ ] Logout limpa sessão e redireciona para /login
- [ ] Usuário sem role em `user_roles` vê erro "Acesso não configurado. Contate a Mesa Central."
- [ ] Rota protegida sem sessão redireciona para /login
- [ ] Estado de loading exibido durante o processo de autenticação
- [ ] Sem hardcode de credenciais em nenhum arquivo

## Checklist técnico

### Flutter

- [ ] Criar `AuthModule` com rota `/auth/`
- [ ] Criar `LoginPage` com campos email, senha e botão entrar
- [ ] Criar `AuthCubit` com states: `AuthInitial`, `AuthLoading`, `AuthSuccess(User)`, `AuthError(message)`
- [ ] Criar use case `SignInWithEmail` → `supabase.auth.signInWithPassword()`
- [ ] Criar use case `GetCurrentSession` → `supabase.auth.currentSession`
- [ ] Após login: buscar role em `user_roles` → navegar para `/missions/`
- [ ] Em `main.dart`: verificar sessão existente antes de renderizar e redirecionar
- [ ] `SignOut` → `supabase.auth.signOut()` + parar GPS + navegar para `/auth/`
- [ ] Token armazenado via `supabase_flutter` (gerencia internamente com `flutter_secure_storage`)

### React

- [ ] Criar `LoginPage.tsx` com form email + senha
- [ ] Criar `useAuth` hook com `signIn`, `signOut`, `user`, `role`, `isLoading`
- [ ] `signIn`: `supabase.auth.signInWithPassword()` → buscar role → armazenar em Zustand
- [ ] `ProtectedRoute` component: se sem sessão, redireciona para `/login`
- [ ] `RoleRoute` component: redireciona para rota correta por papel após login
- [ ] Ao iniciar app: `supabase.auth.getSession()` e popular contexto
- [ ] Listener `supabase.auth.onAuthStateChange` para sincronizar logout em múltiplas abas

## Riscos

- `supabase_flutter` inicialização assíncrona em `main.dart` pode causar flash de tela branca → usar `SplashPage` enquanto verifica sessão
- Supabase free tier tem limite de 50k emails/mês — não é risco para o MVP mas documentar

## Observações para code review

- `AuthCubit` não deve chamar Supabase diretamente — apenas use cases
- `LoginPage` não deve ter lógica de negócio, apenas presentação
- Verificar que `role` nunca é lido de `app_metadata` do JWT (pode estar desatualizado) — sempre buscar de `user_roles` no banco
