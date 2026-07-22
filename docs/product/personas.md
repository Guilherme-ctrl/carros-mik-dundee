# Personas

## 1. Líder de Mesa

**Quem é**

Participante da gincana responsável por coordenar os esforços de uma Mesa. Lidera uma equipe que resolve provas no local. Quando precisa de apoio externo (buscar algo, confirmar informação), solicita um carro.

**Contexto de uso**

- Sentado em uma mesa dentro de um local fechado (barracão, salão)
- Usando tablet ou notebook
- Alta pressão: provas têm tempo limitado
- Pode precisar abrir várias solicitações ao mesmo tempo

**Dores atuais**

- Liga para coordenação, número ocupado
- Manda mensagem no grupo, se perde
- Não sabe se o carro foi despachado ou não
- Não tem feedback do status da missão

**Objetivos no sistema**

- Abrir uma solicitação rapidamente (< 1 minuto)
- Ver se a solicitação foi aceita
- Saber qual carro foi designado
- Acompanhar o status em tempo real
- Falar com o carro pelo WhatsApp se necessário

**Nível técnico**

Médio. Sabe usar aplicativos web, mas não tolera fluxos confusos sob pressão.

---

## 2. Mesa Central

**Quem é**

Equipe da coordenação da gincana responsável por toda a logística de carros. Geralmente 1 a 3 pessoas trabalhando juntas na mesma tela ou em telas paralelas.

**Contexto de uso**

- Desktop grande ou dois monitores
- Visão simultânea de mapa, fila de solicitações e status de carros
- Volume alto de eventos simultâneos
- Tomando decisões rápidas: qual carro mandar para onde

**Dores atuais**

- Mapa mental de onde cada carro está
- Vários WhatsApps abertos ao mesmo tempo
- Não consegue priorizar — tudo chega como urgente
- Perde solicitações no meio das mensagens

**Objetivos no sistema**

- Ver todos os carros no mapa com status em tempo real
- Ver fila de solicitações abertas com prioridade temporal
- Atribuir carro a solicitação em 2 cliques
- Comunicar com motorista pelo sistema ou WhatsApp
- Ver histórico completo de cada missão

**Nível técnico**

Varia. Pode ser desde alguém técnico até um coordenador sem familiaridade com sistemas. A interface deve ser autoexplicativa.

---

## 3. Motorista / Equipe de Carro

**Quem é**

Participante que dirige ou acompanha o carro de apoio. Circula pela cidade aguardando missões. Pode ser piloto (dirige) ou copiloto (opera o celular).

**Contexto de uso**

- Dentro de um carro em movimento
- Usando celular com uma mão (copiloto) ou em pausa (piloto)
- Conectado via 4G — qualidade variável pelo bairro
- Pode receber missões a qualquer momento

**Dores atuais**

- Recebe instrução por mensagem de texto, perde detalhes
- Não tem endereço formatado para o Maps
- Não sabe se a missão foi confirmada
- Comunicação caótica com a coordenação

**Objetivos no sistema**

- Receber notificação imediata quando missão é atribuída
- Ver endereço + objetivo claramente
- Abrir Maps com um toque
- Atualizar status com um toque
- Ter histórico da missão disponível

**Nível técnico**

Básico a médio. App deve funcionar sem tutorial. Botões grandes, texto claro.

---

## 4. Administrador (perfil técnico)

**Quem é**

Responsável por configurar o sistema antes do evento. Pode ser o organizador da gincana ou alguém técnico da equipe.

**Contexto de uso**

- Pré-evento: cadastra líderes, carros, configurações
- Durante o evento: suporte técnico se algo der errado

**Objetivos no sistema**

- Cadastrar líderes com nome, telefone e mesa
- Cadastrar carros com número, piloto, copiloto e telefones
- Ativar/inativar usuários
- Ter acesso total a todos os dados

**Nota:** No MVP, as funções de Admin são exercidas pela própria Mesa Central com permissões de `central_admin`.
