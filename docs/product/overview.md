# Visão Geral do Produto

## O problema

Durante a gincana de Blumenau, equipes em Mesas resolvem provas que frequentemente exigem deslocamento físico pela cidade — buscar um objeto, fotografar um local, falar com alguém, confirmar uma pista.

Para isso existem carros de apoio circulando pela cidade. Hoje o despacho desses carros acontece exclusivamente por WhatsApp e comunicação verbal, gerando:

- **Pedidos perdidos** em meio ao volume de mensagens
- **Duplicidade de acionamentos** — dois carros indo para o mesmo lugar
- **Falta de visibilidade** — não se sabe qual carro está mais próximo
- **Sem histórico** — impossível auditar o que aconteceu
- **Sem priorização** — todos os pedidos chegam com urgência igual
- **Excesso de mensagens** — operação inteira via chat de grupo

## A solução

**Carros Mik Dundee** é uma central operacional de despacho em tempo real.

A Mesa Central tem visão completa: mapa com localização de todos os carros, fila de solicitações abertas, status de cada missão. Com dois cliques, despacha o carro mais próximo.

O motorista recebe a missão no celular em segundos, com endereço, objetivo e link do Maps. Atualiza o status com um toque.

O Líder de Mesa abre solicitações em formulário simples, sem precisar ligar para ninguém, e acompanha o status da sua missão em tempo real.

## Valor entregue

| Para | Antes | Depois |
|------|-------|--------|
| Líder de Mesa | Liga, manda mensagem, espera resposta | Abre solicitação em formulário, acompanha status |
| Mesa Central | Gerencia 20 threads de WhatsApp simultaneamente | Painel único com mapa + fila + status |
| Motorista | Recebe instruções por mensagem, pode perder detalhes | Missão completa no celular, link direto no Maps |
| Coordenação | Não tem visão do que aconteceu | Histórico completo de todas as missões |

## Métricas de sucesso

- Zero missões duplicadas (mesmo carro atribuído duas vezes)
- Tempo entre abertura da solicitação e atribuição do carro < 2 minutos
- Motoristas recebem notificação < 5 segundos após atribuição
- Líder vê status atualizado < 3 segundos após mudança pelo motorista

## Versão 1.0 (MVP — Gincana)

Funcional o suficiente para operar durante o evento. Não precisa ser perfeito, precisa ser confiável.

### Incluído

- Autenticação por email/senha
- Cadastro de líderes e carros pela Mesa Central
- Abertura de solicitações pelos Líderes
- Dashboard da Mesa Central com mapa, carros e solicitações
- Atribuição de carro a solicitação
- App mobile para motoristas com status e navegação
- Rastreamento GPS em tempo real
- Notificação ao motorista quando missão é atribuída
- Compartilhamento WhatsApp de solicitação
- Comentários simples na solicitação
- Histórico de status por missão

### Não incluído no MVP

- Roteamento automático por proximidade
- App para Líderes de Mesa (usam web no tablet)
- Relatórios analíticos pós-evento
- Multi-tenant / múltiplos eventos simultâneos
- Integração com WhatsApp Business API
