# Carros Mik Dundee — Índice da Documentação

Sistema de despacho de veículos em tempo real para a gincana de Blumenau.

---

## Steering (decisões permanentes)

| Arquivo | Conteúdo |
|---------|---------|
| [steering/product.md](steering/product.md) | Visão, escopo, contexto operacional, princípios |
| [steering/tech.md](steering/tech.md) | Stack obrigatória, bibliotecas, arquitetura |
| [steering/structure.md](steering/structure.md) | Estrutura de pastas completa (monorepo) |
| [steering/ui-ux.md](steering/ui-ux.md) | Tema rosa, paleta, layouts, mascote jacaré |
| [steering/conventions.md](steering/conventions.md) | Nomenclatura, padrões Dart/TS/SQL |

---

## Produto

| Arquivo | Conteúdo |
|---------|---------|
| [product/overview.md](product/overview.md) | Problema, solução, valor entregue, MVP |
| [product/personas.md](product/personas.md) | Líder de Mesa, Mesa Central, Motorista, Admin |
| [product/permissions.md](product/permissions.md) | Matriz de permissões por papel, RLS |
| [product/domain.md](product/domain.md) | Entidades, glossário, invariantes, status |
| [product/flows.md](product/flows.md) | Fluxos completos de missão, GPS, WhatsApp |
| [product/requirements.md](product/requirements.md) | Requisitos funcionais e não-funcionais |
| [product/open-questions.md](product/open-questions.md) | Dúvidas em aberto com defaults sugeridos |

---

## Arquitetura

| Arquivo | Conteúdo |
|---------|---------|
| [architecture/database.md](architecture/database.md) | Schema SQL completo com RLS e indexes |
| [architecture/modules.md](architecture/modules.md) | Módulos Flutter, hooks React, Edge Functions, Realtime |

---

## Specs (Stories AIDLC)

| Story | Título | Plataforma |
|-------|--------|-----------|
| [001](specs/001-project-setup/) | Project Setup | Monorepo |
| [002](specs/002-authentication/) | Autenticação | Flutter + React |
| [003](specs/003-role-management/) | Gestão de Papéis | React + Edge Functions |
| [004](specs/004-leader-management/) | Gestão de Líderes | React |
| [005](specs/005-car-management/) | Gestão de Carros | React + Edge Functions |
| [006](specs/006-request-creation/) | Abertura de Solicitação | React |
| [007](specs/007-central-dashboard/) | Dashboard da Mesa Central | React |
| [008](specs/008-car-assignment/) | Atribuição de Carro | React + Supabase RPC |
| [009](specs/009-status-workflow/) | Fluxo de Status | React + Supabase |
| [010](specs/010-driver-mobile-app/) | App Mobile do Motorista | Flutter |
| [011](specs/011-realtime-location/) | Localização em Tempo Real | Flutter + React |
| [012](specs/012-notifications/) | Notificações | Flutter + React + Edge Functions |
| [013](specs/013-whatsapp-share/) | Compartilhamento WhatsApp | Flutter + React |
| [014](specs/014-communication/) | Comunicação por Comentários | Flutter + React |
| [015](specs/015-responsive-polish/) | Polimento Responsivo e UX | Flutter + React |
| [016](specs/016-observability/) | Observabilidade | Supabase + Flutter + React |
| [017](specs/017-production-release/) | Release de Produção | DevOps |

---

## Operação

| Arquivo | Conteúdo |
|---------|---------|
| [runbook.md](runbook.md) | Checklist pré-evento, diagnósticos, escalonamento |

---

## Ordem recomendada de implementação

### Fase 1 — Fundação (stories 001-003)
Base do projeto, autenticação e papéis. Sem isso, nada funciona.

### Fase 2 — Cadastros (stories 004-005)
Líderes e carros. Dados necessários para o fluxo principal.

### Fase 3 — Fluxo core (stories 006-009)
Solicitação → Dashboard → Atribuição → Status. Coração do produto.

### Fase 4 — Mobile (story 010)
App do motorista com fluxo completo.

### Fase 5 — Realtime avançado (stories 011-012)
GPS em tempo real e notificações.

### Fase 6 — UX e comunicação (stories 013-015)
WhatsApp share, comentários, polimento.

### Fase 7 — Produção (stories 016-017)
Observabilidade e deploy.
