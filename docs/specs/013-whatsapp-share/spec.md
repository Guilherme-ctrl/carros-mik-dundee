# 013 — Compartilhamento WhatsApp

## Contexto

Apesar do sistema centralizar a operação, o WhatsApp é o canal de comunicação cultural da gincana. O sistema não elimina o WhatsApp — facilita a comunicação por ele quando necessário. Um botão que gera o texto formatado da solicitação é o bridge entre os dois mundos.

## Objetivo

Botão "Compartilhar no WhatsApp" em toda tela de detalhe de solicitação, gerando texto formatado pronto para colar no WhatsApp.

## Problema

Hoje o líder precisa digitar o endereço e objetivo manualmente para mandar no WhatsApp. O sistema elimina esse trabalho.

## Escopo

- Web: botão que copia texto formatado para clipboard + feedback visual
- Mobile: botão que abre WhatsApp com texto pré-preenchido via `url_launcher`
- Formato padrão de texto definido em produto

## Fora do escopo

- Integração com WhatsApp Business API
- Envio automático de mensagem
- Seleção de contato dentro do app

## Regras de negócio

- RN-13.1: Formato do texto:
  ```
  Prova: {prova}
  
  Nome Líder: {nome_líder}
  Telefone: {telefone_líder}
  
  Endereço: {rua}, {número} - {bairro}
  Maps: {link_maps ou "Não informado"}
  
  Objetivo: {objetivo}
  ```
- RN-13.2: Web: copia para clipboard, exibe toast "Copiado! Cole no WhatsApp"
- RN-13.3: Mobile: abre `whatsapp://send?text=<encoded>` via `url_launcher`
- RN-13.4: Se WhatsApp não instalado no mobile: fallback para copiar texto
- RN-13.5: Botão disponível em qualquer status da solicitação

## Critérios de aceite

- [ ] Botão "Compartilhar no WhatsApp" visível no detalhe de solicitação (web e mobile)
- [ ] Web: clicar no botão copia o texto formatado e exibe toast
- [ ] Mobile: clicar no botão abre WhatsApp com o texto pré-preenchido
- [ ] Texto formatado correto com todos os campos
- [ ] Se `maps_link` está vazio, exibe "Não informado" no campo Maps
- [ ] WhatsApp não instalado no mobile: exibe opção alternativa de copiar texto
- [ ] Botão com ícone do WhatsApp (logo verde)

## Checklist técnico

### Web

- [ ] Criar `web/src/shared/components/WhatsAppShareButton.tsx`
- [ ] Função `formatRequestForWhatsApp(request, leader): string`
- [ ] `navigator.clipboard.writeText(text)` com fallback para `document.execCommand('copy')`
- [ ] Toast de confirmação com `react-hot-toast`
- [ ] Adicionar botão na `RequestDetailSidebar` e `RequestsListPage` (no card de detalhe)

### Flutter

- [ ] Criar `WhatsAppShareButton` widget em `shared/widgets/`
- [ ] Função `formatRequestForWhatsApp(Mission mission): String`
- [ ] `url_launcher`: `launchUrl(Uri.parse('whatsapp://send?text=${Uri.encodeComponent(text)}'))`
- [ ] Verificar `canLaunchUrl` antes de abrir; fallback para clipboard se não disponível
- [ ] Adicionar widget na `ActiveMissionCard`

## Riscos

- `whatsapp://` scheme pode não funcionar em todos os dispositivos (versões antigas de WhatsApp)
- Texto longo pode ser truncado em alguns clientes WhatsApp

## Observações para code review

- Telefone do líder deve ser formatado sem espaços/traços para facilitar discagem manual
- `encodeComponent` é obrigatório — endereços com vírgulas e acentos quebram a URL sem encoding
