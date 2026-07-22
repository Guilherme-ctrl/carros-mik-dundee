# 004 — Gestão de Líderes

## Contexto

Líderes de Mesa são cadastrados pela Mesa Central antes do evento. O cadastro de líderes alimenta o dropdown "Líder" no formulário de abertura de solicitação. O telefone do líder é usado na formatação WhatsApp e para contato direto.

## Objetivo

CRUD de líderes de mesa pela Mesa Central via interface web.

## Problema

Sem líderes cadastrados, o formulário de solicitação não tem dados no dropdown. Além disso, o telefone do líder precisa estar disponível para o motorista entrar em contato.

## Escopo

- Listagem de líderes com nome, mesa, telefone e status
- Criar líder
- Editar líder
- Inativar / reativar líder
- Líderes inativos não aparecem no dropdown de solicitações

## Fora do escopo

- Vinculação de líder a usuário do sistema (campo `user_id` existe mas é opcional no MVP)
- Histórico de solicitações por líder (somente na view de solicitações)

## Regras de negócio

- RN-04.1: `central_admin` e `central_operator` podem gerenciar líderes
- RN-04.2: Nome e telefone são obrigatórios; `table_name` é opcional mas recomendado
- RN-04.3: Líderes com `is_active = false` não aparecem no dropdown de solicitações
- RN-04.4: Líder inativo não pode abrir solicitações (validação no frontend)
- RN-04.5: Telefone exibido no formato `(XX) XXXXX-XXXX` na UI; armazenado sem formatação

## Critérios de aceite

- [ ] Tela `/admin/leaders` lista líderes ativos e inativos com badge de status
- [ ] Botão "Novo Líder" abre formulário com nome (obrig.), telefone (obrig.), mesa (opcional)
- [ ] Líder criado aparece imediatamente na lista
- [ ] Edição preserva todos os campos
- [ ] Inativar solicita confirmação e move leader para estado inativo
- [ ] Reativar restaura status ativo
- [ ] Dropdown de líderes em solicitações mostra apenas ativos, ordenados por nome

## Checklist técnico

- [ ] Criar `supabase/migrations/002_create_leaders.sql`
- [ ] Criar `web/src/features/leaders/LeadersPage.tsx`
- [ ] Criar `web/src/features/leaders/useLeaders.ts`
- [ ] Criar `LeaderFormModal.tsx` para criar e editar
- [ ] Mutation de inativar: `UPDATE leaders SET is_active = false WHERE id = ?`
- [ ] `useLeaders({ activeOnly: true })` para o dropdown de solicitações
- [ ] Adicionar rota `/admin/leaders` ao router

## Riscos

- Volume de líderes pode ser alto (até 30) — paginação não necessária no MVP mas manter em mente

## Observações para code review

- Telefone deve ser armazenado sem formatação (apenas dígitos) para facilitar uso no WhatsApp link
- Verificar que dropdown de solicitações filtra `is_active = true` via query, não no cliente
