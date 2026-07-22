# 006 — Abertura de Solicitação

## Contexto

O Líder de Mesa precisa criar uma solicitação quando a prova exige apoio externo. Esse é o evento mais frequente do sistema — ocorre dezenas de vezes durante a gincana. A interface deve ser rápida e simples.

## Objetivo

Formulário de criação de solicitação para Líderes de Mesa na web, com validação e feedback imediato.

## Problema

Hoje líderes ligam ou mandam mensagem para a coordenação. O formulário estruturado garante que as informações necessárias chegam completas e com registro de horário.

## Escopo

- Formulário web de criação de solicitação
- Campos: prova, etapa, líder (dropdown), rua, número, bairro, objetivo, link Maps (opcional), observações (opcional)
- `created_at` registrado automaticamente em UTC, exibido em GMT-3
- Status inicial `open`
- Visualização da lista de solicitações do líder
- Cancelamento de solicitação própria (status `open` ou `under_review`)

## Fora do escopo

- Upload de foto na solicitação
- Geolocalização automática do endereço
- Busca de endereço por CEP

## Regras de negócio

- RN-06.1: Prova, etapa, líder, rua, número, bairro e objetivo são obrigatórios
- RN-06.2: Link Maps e observações são opcionais
- RN-06.3: Líder selecionado vem do cadastro de líderes ativos
- RN-06.4: `leader_user_id` é preenchido automaticamente com `auth.uid()` (para RLS)
- RN-06.5: Solicitação criada com status `open`
- RN-06.6: Líder só pode cancelar solicitação própria enquanto status for `open` ou `under_review`
- RN-06.7: `created_at` em UTC, exibido como `DD/MM HH:mm` no horário GMT-3

## Critérios de aceite

- [ ] Formulário em `/requests/new` com todos os campos obrigatórios e opcionais
- [ ] Dropdown de líderes mostra apenas ativos, ordenados por nome
- [ ] Validação inline: campos obrigatórios em vermelho se vazios ao tentar salvar
- [ ] Ao salvar com sucesso: redireciona para lista de solicitações com toast "Solicitação aberta!"
- [ ] `created_at` exibido em GMT-3 (`DD/MM HH:mm`)
- [ ] Lista `/requests` mostra as solicitações do líder logado, mais recentes primeiro
- [ ] Status badge colorido conforme steering/ui-ux.md
- [ ] Botão "Cancelar" disponível apenas para status `open` e `under_review`
- [ ] Cancelamento solicita confirmação antes de executar
- [ ] Solicitação cancelada aparece na lista com badge "Cancelada" mas não pode ser alterada

## Checklist técnico

- [ ] Criar `supabase/migrations/004_create_requests.sql` com tabela, enum `request_status`, RLS e indexes
- [ ] Criar `supabase/migrations/005_create_request_history.sql`
- [ ] Trigger: ao INSERT em `requests`, inserir entrada em `request_history` com `to_status = 'open'`
- [ ] Criar `web/src/features/requests/NewRequestPage.tsx`
- [ ] Criar `web/src/features/requests/RequestsListPage.tsx`
- [ ] Criar `web/src/features/requests/useRequests.ts`
- [ ] `createRequest` mutation insere na tabela e redireciona
- [ ] `cancelRequest` mutation valida status antes de cancelar
- [ ] `StatusBadge` component com cores por status
- [ ] Subscription Realtime em `requests` para atualizar lista do líder em tempo real
- [ ] Formatar datas com `date-fns` + `ptBR` locale

## Riscos

- Se o líder logado não tiver um `leader_id` correspondente na tabela `leaders`, o formulário não funciona — precisa de vinculação `leaders.user_id → auth.users.id`
- Validar que `leader_user_id` na tabela está sendo preenchido corretamente para o RLS funcionar

## Observações para code review

- O campo `leader_id` no formulário é o ID na tabela `leaders` (entidade de negócio), não o `auth.uid()`
- `leader_user_id` na tabela `requests` é o `auth.uid()` — usado apenas para RLS
- O trigger de inserção no `request_history` deve usar `SECURITY DEFINER` para contornar RLS na inserção
