# Fluxos

## Fluxo principal — ciclo completo de uma missão

```
[Líder de Mesa]                [Mesa Central]               [Motorista]
      │                              │                           │
      │  1. Abre solicitação         │                           │
      │  (prova, endereço,           │                           │
      │   objetivo, link Maps)       │                           │
      │──────────────────────────────▶                           │
      │                              │                           │
      │                              │  2. Vê solicitação        │
      │                              │  no painel (ABERTA)       │
      │                              │                           │
      │                              │  3. Verifica carros       │
      │                              │  disponíveis no mapa      │
      │                              │                           │
      │                              │  4. Atribui carro         │
      │                              │  (CARRO DESIGNADO)        │
      │                              │──────────────────────────▶│
      │                              │                           │  5. Recebe notificação
      │                              │                           │  "Nova missão atribuída!"
      │  6. Status atualizado        │                           │
      │  "Carro Designado"           │                           │  7. Toca em "Iniciar"
      │◀─────────────────────────────────────────────────────────│
      │                              │                           │  (A CAMINHO)
      │                              │                           │
      │                              │                           │  8. Chega no local
      │                              │                           │  Toca em "Cheguei"
      │                              │                           │  (NO LOCAL)
      │                              │                           │
      │                              │                           │  9. Executa missão
      │                              │                           │  Toca em "Concluir"
      │                              │                           │  (CONCLUÍDA)
      │  10. Status: CONCLUÍDA ✅    │                           │
      │◀─────────────────────────────────────────────────────────│
```

---

## Fluxo de status de missão

```
         ┌──────────┐
    ──▶  │  ABERTA  │
         └────┬─────┘
              │ Mesa Central viu e está avaliando
              ▼
       ┌────────────┐
       │ EM ANÁLISE │
       └─────┬──────┘
             │ Mesa Central atribuiu um carro
             ▼
      ┌──────────────┐
      │CARRO DESIGNADO│
      └──────┬────────┘
             │ Motorista toca "Iniciar missão"
             ▼
       ┌────────────┐
       │ A CAMINHO  │
       └─────┬──────┘
             │ Motorista toca "Cheguei"
             ▼
      ┌────────────┐
      │  NO LOCAL  │
      └─────┬──────┘
            ├─────────────────────────────┐
            │ Motorista toca "Retornando" │ (opcional — se precisar voltar)
            ▼                             │
    ┌────────────┐                        │
    │ RETORNANDO │◀───────────────────────┘
    └─────┬──────┘
          │ Motorista toca "Concluir"     │ OU: No local → Concluir diretamente
          ▼                               ▼
      ┌──────────┐                  ┌──────────┐
      │ CONCLUÍDA│                  │ CONCLUÍDA│
      └──────────┘                  └──────────┘

Cancelamento (qualquer estado exceto CONCLUÍDA):
Líder ou Mesa Central → CANCELADA
```

### Regras de transição

| De | Para | Quem pode |
|----|------|-----------|
| `open` | `under_review` | Mesa Central |
| `open` | `car_assigned` | Mesa Central (skip análise) |
| `open` | `cancelled` | Líder (própria), Mesa Central |
| `under_review` | `car_assigned` | Mesa Central |
| `under_review` | `cancelled` | Líder (própria), Mesa Central |
| `car_assigned` | `on_the_way` | Motorista |
| `car_assigned` | `cancelled` | Mesa Central |
| `on_the_way` | `on_site` | Motorista |
| `on_site` | `returning` | Motorista |
| `on_site` | `completed` | Motorista |
| `returning` | `completed` | Motorista |
| `completed` | — | Nenhum (estado final) |
| `cancelled` | — | Nenhum (estado final) |

---

## Fluxo de abertura de solicitação (Líder de Mesa — Web)

```
1. Líder acessa sistema no tablet
2. Clica em "Nova Solicitação"
3. Preenche formulário:
   - Prova (texto livre ou dropdown de provas cadastradas)
   - Etapa (número)
   - Líder (próprio nome, pré-preenchido)
   - Endereço: Rua, Número, Bairro
   - Objetivo (texto)
   - Link Maps (opcional — pode ser preenchido depois)
   - Observações (opcional)
4. Clica "Abrir Solicitação"
5. Sistema registra created_at em UTC, exibe em GMT-3
6. Solicitação aparece no painel da Mesa Central como ABERTA
7. Líder vê solicitação na sua lista com status ABERTA
```

---

## Fluxo de despacho (Mesa Central — Web)

```
1. Mesa Central vê solicitação ABERTA no painel esquerdo
2. Clica na solicitação para ver detalhes
3. No painel central, verifica carros disponíveis
4. No mapa, vê posição atual de cada carro
5. Decide qual carro despachá
6. Clica "Atribuir" no card do carro escolhido
7. Confirma ("Atribuir carro 03 para esta missão?")
8. Sistema:
   a. Muda status para car_assigned
   b. Muda Car.operational_status para on_mission
   c. Cria entrada em request_history
   d. Dispara notificação para motorista
   e. Atualiza painel em tempo real
9. Líder de Mesa recebe atualização em tempo real
```

---

## Fluxo do motorista (Mobile Flutter)

```
1. Motorista abre app → Login
2. Tela inicial: lista de missões atribuídas (geralmente 1 ativa)
3. Recebe push notification → missão nova
4. Tela de missão ativa:
   - Prova, etapa, líder
   - Endereço completo
   - Objetivo
   - Observações
   - Botão "Abrir Maps" → url_launcher com link
   - Botão de status (grande, rosa)
5. Toca "Iniciar missão" → on_the_way
6. Dirige até o local
7. Toca "Cheguei" → on_site
8. Executa a missão
9. Toca "Concluir" → completed
10. Volta para tela de missões (pode receber próxima)
```

---

## Fluxo de compartilhamento WhatsApp

```
1. Em qualquer tela de detalhe de solicitação (Web ou Mobile)
2. Botão "Compartilhar no WhatsApp"
3. Sistema gera texto formatado:

   Prova: {prova}
   
   Nome Líder: {nome_líder}
   Telefone: {telefone_líder}
   
   Endereço: {rua}, {número} - {bairro}
   Maps: {link_maps}
   
   Objetivo: {objetivo}

4. Web: copia para clipboard + toast "Copiado!"
5. Mobile: abre WhatsApp com texto pré-preenchido via url_launcher
         (whatsapp://send?text=...)
```

---

## Fluxo de localização GPS (Background)

```
1. Motorista faz login no app
2. App solicita permissão de localização
3. LocationService inicia tracking em background
4. A cada 10 segundos:
   a. geolocator.getCurrentPosition()
   b. supabase.from('car_locations').upsert({ car_id, lat, lng, recorded_at })
   c. Mesa Central vê marcador atualizado no mapa (via Realtime)
5. Ao fazer logout ou fechar app:
   a. LocationService para
   b. Car.operational_status não muda automaticamente
      (motorista deve encerrar turno manualmente)
```
