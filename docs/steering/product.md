# Steering — Produto

## Nome do sistema

**Carros Mik Dundee**

## Contexto operacional

Sistema de despacho de veículos em tempo real para gincanas realizadas em Blumenau.

Durante a gincana, diversas equipes operam em locais chamados **Mesas**. As mesas resolvem desafios, provas, enigmas e tarefas de lógica. Frequentemente uma prova exige que alguém vá fisicamente a algum ponto da cidade — buscar objeto, coletar informação, confirmar pista, fotografar local, falar com alguém.

Para isso existem **equipes de carros** espalhadas pela cidade. Hoje esse despacho acontece por WhatsApp e comunicação verbal, gerando pedidos perdidos, duplicidade de acionamentos e falta de rastreabilidade.

## Objetivo central

Centralizar toda a operação de despacho em uma plataforma que permita:

- criar solicitações com destino e objetivo claros;
- visualizar carros disponíveis e sua localização em tempo real;
- atribuir missões com um clique;
- motoristas receberem e atualizarem missões em tempo real;
- a Mesa Central ter controle total da operação ao vivo.

## Três perfis principais

| Perfil | Plataforma | Papel |
|--------|-----------|-------|
| **Líder de Mesa** | Web (tablet/desktop) | Abre solicitações com destino e objetivo |
| **Mesa Central** | Web (desktop) | Gerencia toda a operação, despacha carros |
| **Motorista / Equipe de Carro** | Mobile Flutter (Android/iOS) | Recebe e executa missões |

## Escopo do produto

### No escopo

- Abertura de solicitações por Líderes de Mesa
- Despacho de carros pela Mesa Central
- Rastreamento GPS de carros em tempo real
- Atualização de status de missões pelos motoristas
- Notificações em tempo real de atribuição de missão
- Compartilhamento de solicitação formatada para WhatsApp
- Comunicação simples por comentários na solicitação
- Cadastro de líderes e carros pela Mesa Central
- Histórico de missões por evento

### Fora do escopo (MVP)

- App web para motoristas (apenas Flutter mobile)
- Roteamento automático / otimização de rota
- Gamificação e pontuação de carros
- Integração direta com WhatsApp Business API
- Relatórios analíticos avançados pós-evento
- Multi-tenant (múltiplas gincanas simultâneas)

## Princípios do produto

- **Operação ao vivo:** o sistema deve funcionar em contexto de alta pressão e velocidade
- **Zero curva de aprendizado:** operadores devem conseguir usar sem treinamento
- **Redundância de comunicação:** botão de WhatsApp sempre disponível como fallback
- **Confiabilidade sobre funcionalidade:** melhor simples e que funciona do que sofisticado e instável
- **Tempo real não é opcional:** atualizações devem aparecer em segundos, não minutos

## Contexto de uso

- Evento único ou recorrente (gincana anual)
- Duração típica: 1 dia, várias horas de operação intensa
- Número de carros: estimativa de 5 a 20 carros ativos simultâneos
- Número de mesas: estimativa de 5 a 30 mesas
- Ambiente: cidade de Blumenau, conexão 4G/5G, eventualmente WiFi
- Pico de uso: momentos de transição entre provas
