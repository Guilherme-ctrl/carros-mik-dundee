# Steering — UI/UX

## Identidade visual

| Atributo | Valor |
|----------|-------|
| Nome exibido | Carros Mik Dundee |
| Mascote | Jacaré |
| Cor primária | Rosa (`#E91E8C` sugerido — ajustar para tom operacional) |
| Cor secundária | Preto / cinza escuro (fundo operacional) |
| Sensação transmitida | Rapidez, despacho, operação ao vivo, coordenação logística |

## Paleta de cores sugerida

```
primário:    #E91E8C  (rosa vibrante)
primário-dark: #C4157A
fundo:       #111318  (preto operacional)
superfície:  #1C2028
borda:       #2A3040
texto:       #F0F2F5
texto-muted: #8B93A5

status-aberta:    #60A5FA  (azul)
status-analise:   #FBBF24  (âmbar)
status-designado: #A78BFA  (roxo)
status-acaminho:  #34D399  (verde)
status-nolocal:   #10B981  (verde escuro)
status-retornando:#6EE7B7
status-concluida: #4ADE80
status-cancelada: #F87171  (vermelho)
```

## Tom e voz

- Direto, operacional
- Sem floreios ou linguagem poética
- Verbos de ação: "Atribuir", "Despachar", "Confirmar", "Abrir"
- Feedback imediato: "Missão atribuída!", "Carro chegou!", "Solicitação aberta!"

## Mobile — Flutter

### Princípios

- Telas simples: uma ação principal por tela
- Botões grandes (mínimo 48dp) — operadores com luva ou em movimento
- Legibilidade máxima: texto claro sobre fundo escuro
- Status da missão sempre visível na tela principal
- Mapa como referência, não como interface principal de navegação
- Vibração + som ao receber nova missão

### Fluxo principal do motorista

```
Login
  └─ Tela de Missões (lista de missões atribuídas)
       ├─ Missão ativa (card expandido com endereço, objetivo, botão Maps)
       │    ├─ [Botão] Iniciar missão → status: A caminho
       │    ├─ [Botão] Cheguei → status: No local
       │    ├─ [Botão] Retornando → status: Retornando
       │    └─ [Botão] Concluir → status: Concluída
       └─ Histórico de missões do dia
```

### Tela de missão ativa

```
┌─────────────────────────────────┐
│  [MISSÃO #042]         [A CAMINHO] │
│─────────────────────────────────│
│  Prova: Busca histórica          │
│  Etapa: 3                        │
│─────────────────────────────────│
│  📍 Rua XV de Novembro, 100      │
│     Centro — Blumenau            │
│  [Abrir no Maps]                 │
│─────────────────────────────────│
│  Objetivo:                       │
│  Fotografar a fachada do museu   │
│  e trazer o bilhete azul         │
│─────────────────────────────────│
│  Obs: Perguntar por João         │
│─────────────────────────────────│
│      [CHEGUEI NO LOCAL]          │
└─────────────────────────────────┘
```

## Web — React

### Princípios

- Dashboard principal da Mesa Central: três painéis simultâneos
- Atualização em tempo real sem necessidade de refresh
- Badges de status coloridos e legíveis
- Ações de despacho em no máximo 2 cliques
- Responsive: funcional em tablet (768px+) e ótimo em desktop (1280px+)

### Layout da Mesa Central (desktop)

```
┌──────────────────────────────────────────────────────────────┐
│  [🐊 Carros Mik Dundee]     Mesa Central    [João]  [Sair]  │
├─────────────────┬────────────────────┬───────────────────────┤
│  SOLICITAÇÕES   │    CARROS           │       MAPA            │
│  (abertas: 4)   │  (disponíveis: 3)  │                       │
│─────────────────│────────────────────│    [mapa cidade]      │
│  #041 ABERTA    │  🟢 Carro 03       │    [marcadores GPS]   │
│  Mesa 7 · 14:32 │     Disponível     │                       │
│  Centro         │     Pedro / Ana    │                       │
│  [Detalhes]     │  [Atribuir ▼]      │                       │
│─────────────────│────────────────────│                       │
│  #042 ANÁLISE   │  🟡 Carro 07       │                       │
│  Mesa 12· 14:28 │     Em missão      │                       │
│  Garcia         │     Carlos / Lucia │                       │
│  [Detalhes]     │                    │                       │
└─────────────────┴────────────────────┴───────────────────────┘
```

### Layout do Líder de Mesa (tablet)

```
┌──────────────────────────────────┐
│  [🐊] Mesa 7 — Carros Mik Dundee │
├──────────────────────────────────┤
│  [+ Nova Solicitação]            │
├──────────────────────────────────┤
│  Minhas solicitações hoje:       │
│  ─────────────────────────────   │
│  #041 · Prova 3 · Centro         │
│  Status: CARRO DESIGNADO 🟣      │
│  Carro 03 a caminho              │
│  ─────────────────────────────   │
│  #038 · Prova 1 · Garcia         │
│  Status: CONCLUÍDA ✅            │
└──────────────────────────────────┘
```

## Componentes reutilizáveis

| Componente | Uso |
|-----------|-----|
| `StatusBadge` | Badge colorido conforme status da missão |
| `CarCard` | Card de carro com status, piloto, copiloto |
| `RequestCard` | Card de solicitação com prova, endereço, status |
| `MapView` | Mapa com marcadores de carros e destinos |
| `WhatsAppShareButton` | Botão que copia texto formatado + feedback |
| `MissionActionButton` | Botão grande do motorista para mudar status |
| `CommentTimeline` | Timeline de comentários da solicitação |

## Mascote

O Jacaré aparece:
- Na splash screen / logo do app
- Na tela de loading inicial
- Em estados vazios ("Nenhuma missão atribuída")
- NÃO em telas operacionais críticas (mapa, despacho, status)
