# 025 — WhatsApp com Abertura Direta e Mensagem Pré-Pronta

## Contexto

O spec 013 implementou o botão de WhatsApp na tela de detalhes da solicitação (web) como "copiar texto para clipboard + toast". No mobile (Flutter), o botão já abre o WhatsApp via `url_launcher`. A inconsistência exige que o usuário no web copie o texto e abra o WhatsApp manualmente — etapas desnecessárias durante um evento ao vivo.

Além disso, o comportamento atual não é direcionado: o texto copiado é o resumo da solicitação inteira, não uma mensagem endereçada a um contato específico (motorista ou líder).

## Objetivo

Substituir o comportamento de "copiar para clipboard" na web por abertura direta do WhatsApp com uma mensagem pré-pronta endereçada ao número do motorista ou do líder da solicitação.

## Problema

O operador perde tempo copiando texto e abrindo o WhatsApp manualmente. Um link `wa.me` resolve em um clique.

## Escopo

- Web: botão de WhatsApp para o **motorista** do carro atribuído (se houver carro atribuído)
- Web: botão de WhatsApp para o **líder** da solicitação
- Substituição do comportamento de clipboard pelo link `wa.me`
- Mensagens pré-prontas por destinatário (motorista e líder)

## Fora do escopo

- Mobile Flutter (comportamento atual via `url_launcher` já é adequado)
- Integração com WhatsApp Business API
- Envio automático de mensagem
- Outros botões de WhatsApp fora da tela de detalhes da solicitação

## Regras de negócio

- RN-25.1: URL de abertura: `https://wa.me/55{numero_sem_formatacao}?text={mensagem_codificada}`
  - O número deve ser enviado sem `+`, espaços ou caracteres especiais (ex: `5549996574766`)
- RN-25.2: Mensagem pré-pronta para o **motorista**:
  `"Olá {nome_motorista}, você tem uma missão aguardando."`
- RN-25.3: Mensagem pré-pronta para o **líder**:
  `"Olá {nome_lider}, você tem uma atualização na sua solicitação."`
- RN-25.4: Botão do motorista visível apenas quando há carro atribuído à solicitação (`car_id` preenchido)
- RN-25.5: Botão do líder sempre visível (toda solicitação tem líder)
- RN-25.6: Link abre em nova aba (`target="_blank"`) para não tirar o operador do dashboard
- RN-25.7: Número deve ser extraído sem o prefixo `+55` armazenado — usar apenas os dígitos após o `+`

## Critérios de aceite

- [ ] Tela de detalhes de solicitação exibe botão WhatsApp para o líder
- [ ] Tela de detalhes de solicitação exibe botão WhatsApp para o motorista (apenas quando carro atribuído)
- [ ] Clicar em qualquer dos botões abre o WhatsApp (web ou app) com o número e mensagem pré-preenchidos
- [ ] Mensagem do motorista: "Olá [nome], você tem uma missão aguardando."
- [ ] Mensagem do líder: "Olá [nome], você tem uma atualização na sua solicitação."
- [ ] Link abre em nova aba sem sair do dashboard
- [ ] Números com `+55` armazenados são convertidos corretamente para o formato `wa.me`

## Checklist técnico

### React

- [ ] Criar utilitário `buildWhatsAppUrl(phone: string, message: string): string` em `web/src/shared/utils/whatsapp.ts`:
  - Remove `+`, espaços e caracteres não numéricos do telefone
  - Se não começar com `55`, prefixar com `55`
  - Retorna `https://wa.me/${digits}?text=${encodeURIComponent(message)}`
- [ ] Criar componente `WhatsAppContactButton.tsx` em `web/src/shared/components/`:
  - Props: `name: string`, `phone: string`, `messageTemplate: 'driver' | 'leader'`
  - Renderiza `<a href={url} target="_blank" rel="noopener noreferrer">` com ícone do WhatsApp e label "WhatsApp [nome]"
- [ ] Na `RequestDetailSidebar.tsx` (ou componente equivalente de detalhe), substituir o `WhatsAppShareButton` atual por:
  - `<WhatsAppContactButton>` para o líder (sempre visível)
  - `<WhatsAppContactButton>` para o motorista (condicional: `request.car?.driver_name && request.car?.driver_phone`)
- [ ] Remover ou deprecar o comportamento de clipboard do `WhatsAppShareButton` anterior (spec 013) — substituído por esta spec

## Riscos

- Número armazenado sem `+55` ou com zero à frente do DDD (ex: `04996574766`) gera link inválido — a spec 026 (máscara de telefone) resolve na raiz; esta spec deve tratar o dado existente com limpeza defensiva no utilitário

## Observações para code review

- `encodeURIComponent` é obrigatório — nomes com acentos e espaços quebram a URL
- Testar com número no formato atual do banco antes de assumir o formato pós-026
