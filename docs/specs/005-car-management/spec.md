# 005 — Gestão de Carros

## Contexto

Cada veículo de apoio da gincana é um "carro" no sistema. O carro tem número identificador, piloto, copiloto e telefones. O status operacional do carro determina se ele pode receber missões.

## Objetivo

CRUD de carros pela Mesa Central com gestão de status operacional.

## Problema

Sem carros cadastrados, o despacho de missões não é possível. O status operacional é crítico para que a Mesa Central saiba quais carros estão disponíveis.

## Escopo

- Listagem de carros com número, piloto, copiloto, status operacional
- Criar carro
- Editar carro
- Alterar status operacional manualmente
- Vinculação de carro ao usuário mobile do motorista (`driver_user_id`)

## Fora do escopo

- Histórico de missões por carro (visível na view de solicitações)
- Telemetria de combustível, quilometragem etc.

## Regras de negócio

- RN-05.1: Número do carro deve ser único
- RN-05.2: Piloto e telefone do piloto são obrigatórios; copiloto é opcional
- RN-05.3: Status operacional: `available`, `on_mission`, `offline`, `unavailable`
- RN-05.4: Apenas carros `available` podem ser atribuídos a missões
- RN-05.5: Ao atribuir missão, sistema automaticamente muda carro para `on_mission`
- RN-05.6: Ao concluir ou cancelar missão, sistema automaticamente muda carro para `available`
- RN-05.7: Mesa Central pode forçar mudança manual de status em qualquer direção
- RN-05.8: `driver_user_id` vincula o carro ao usuário que usa o app mobile — necessário para notificações e permissões RLS

## Critérios de aceite

- [ ] Tela `/admin/cars` lista todos os carros com badges de status operacional coloridos
- [ ] Botão "Novo Carro" abre formulário completo
- [ ] Número do carro é único (erro claro se duplicado)
- [ ] Dropdown de status operacional permite mudança manual
- [ ] Campo "Motorista (app)" é dropdown de usuários com papel `driver`
- [ ] Carro criado aparece na lista imediatamente
- [ ] Status muda em tempo real via Realtime (outro operador muda → aparece aqui)

## Checklist técnico

- [ ] Criar `supabase/migrations/003_create_cars.sql` com tabela, enum e RLS conforme database.md
- [ ] Criar `web/src/features/cars/CarsPage.tsx`
- [ ] Criar `web/src/features/cars/useCars.ts`
- [ ] Criar `CarFormModal.tsx` com todos os campos
- [ ] Dropdown de `driver_user_id`: busca usuários com `role = 'driver'` em `user_roles JOIN auth.users`
- [ ] `StatusSelector` inline na listagem para mudança rápida
- [ ] Subscription Realtime em `cars` para atualizar status em tempo real no dashboard

## Riscos

- Join de `user_roles` com `auth.users` requer query específica ou view — Supabase não expõe `auth.users` diretamente via PostgREST; resolver via Edge Function ou view customizada
- Status automático (`on_mission → available`) deve ser feito no servidor (Edge Function) para não depender do cliente

## Observações para code review

- `CarFormModal` deve ser reutilizável para criar e editar (prop `car?: Car`)
- Status badge deve usar as cores definidas em steering/ui-ux.md
- Verificar que a auto-mudança de status ao concluir missão é feita no servidor, não no cliente
