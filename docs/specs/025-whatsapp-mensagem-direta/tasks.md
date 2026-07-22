# Tasks — 025 WhatsApp com Abertura Direta e Mensagem Pré-Pronta

## React

- [ ] **T25.1** Criar `web/src/shared/utils/whatsapp.ts` com a função `buildWhatsAppUrl(phone, message)`:
  - Strip de tudo que não é dígito: `phone.replace(/\D/g, '')`
  - Se resultado não começa com `55`, prefixar: `'55' + digits`
  - Retornar `https://wa.me/${digits}?text=${encodeURIComponent(message)}`

- [ ] **T25.2** Criar `web/src/shared/components/WhatsAppContactButton.tsx`:
  - Props: `name: string`, `phone: string | null | undefined`, `messageTemplate: 'driver' | 'leader'`
  - Montar a mensagem conforme `messageTemplate` substituindo `{nome}` pelo `name`
  - Renderizar `<a>` com `href={buildWhatsAppUrl(...)}`, `target="_blank"`, `rel="noopener noreferrer"`, ícone WhatsApp (SVG verde) e label
  - Se `phone` for nulo/vazio, renderizar botão desabilitado com tooltip "Telefone não cadastrado"

- [ ] **T25.3** Na tela de detalhes da solicitação (localizar `RequestDetailSidebar.tsx` ou equivalente):
  - Substituir `WhatsAppShareButton` (clipboard) por dois `WhatsAppContactButton`:
    - Líder: `<WhatsAppContactButton name={request.leader.name} phone={request.leader.phone} messageTemplate="leader" />`
    - Motorista: renderizar apenas quando `request.car?.driver_name` existir: `<WhatsAppContactButton name={request.car.driver_name} phone={request.car.driver_phone} messageTemplate="driver" />`

## Testes manuais

- [ ] **T25.4** Abrir detalhe de solicitação com carro atribuído → dois botões WhatsApp visíveis (líder e motorista)
- [ ] **T25.5** Abrir detalhe de solicitação sem carro atribuído → apenas botão do líder visível
- [ ] **T25.6** Clicar botão do motorista → WhatsApp abre em nova aba com número e mensagem "Olá [nome], você tem uma missão aguardando."
- [ ] **T25.7** Clicar botão do líder → WhatsApp abre em nova aba com mensagem "Olá [nome], você tem uma atualização na sua solicitação."
- [ ] **T25.8** Testar com número no banco com `+55` no prefixo → link `wa.me` gerado corretamente
