# Tasks — 013 Compartilhamento WhatsApp

## Web

- [x] **T13.1** Criar função `formatRequestForWhatsApp(request, leader): string` em `src/shared/lib/`
- [x] **T13.2** Criar `web/src/shared/components/WhatsAppShareButton.tsx` com ícone e lógica de clipboard
- [x] **T13.3** Implementar `navigator.clipboard.writeText()` com fallback `document.execCommand('copy')`
- [x] **T13.4** Adicionar toast "Copiado! Cole no WhatsApp" com ícone de sucesso
- [x] **T13.5** Integrar `WhatsAppShareButton` na `RequestDetailSidebar`
- [ ] **T13.6** Testar cópia em Chrome, Safari e Firefox

## Flutter

- [x] **T13.7** Criar função `formatRequestForWhatsApp(Mission mission): String` em `shared/lib/`
- [x] **T13.8** Criar `WhatsAppShareButton` widget em `shared/widgets/`
- [x] **T13.9** Implementar `url_launcher` com `whatsapp://send?text=` e `Uri.encodeComponent`
- [x] **T13.10** Verificar `canLaunchUrl` e mostrar `Clipboard.setData` como fallback
- [x] **T13.11** Integrar widget na `ActiveMissionCard`
- [ ] **T13.12** Testar em Android com WhatsApp instalado
- [ ] **T13.13** Testar fallback de clipboard quando WhatsApp não disponível
