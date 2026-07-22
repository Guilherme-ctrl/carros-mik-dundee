# Tasks — 026 Máscara e Padronização de Telefone com +55

## React

- [ ] **T26.1** Criar `web/src/shared/utils/phone.ts`:
  - `formatPhoneForStorage(raw: string): string`
    - Strip de tudo que não é dígito: `raw.replace(/\D/g, '')`
    - Remover zero à frente do DDD se presente (11+ dígitos começando com 0)
    - Retornar `'+55' + digits`
  - `formatPhoneForDisplay(stored: string): string`
    - Se começa com `+55`: retornar os 10-11 dígitos seguintes como `DD DDDDD-DDDD`
    - Caso contrário: retornar `stored` como está (dado legado)
  - `stripPhonePrefix(stored: string): string`
    - Retornar apenas os dígitos após `+55` para popular o input de edição

- [ ] **T26.2** Criar `web/src/shared/components/PhoneInput.tsx`:
  - Renderizar `<span>+55 </span>` + `<input type="tel" inputMode="numeric" />` lado a lado
  - `onChange` no input: filtrar não-dígitos, aplicar máscara progressiva `DD DDDDD-DDDD`, chamar `props.onChange(formatPhoneForStorage(value))`
  - `value` exibido no input = `stripPhonePrefix(props.value)` formatado com máscara
  - Validação: chamar `props.onError` se dígitos < 10

- [ ] **T26.3** Em `LeaderFormModal.tsx`: substituir campo de telefone por `<PhoneInput value={form.phone} onChange={(v) => setForm({...form, phone: v})} />`

- [ ] **T26.4** Localizar outros formulários com campo telefone (ex: formulário de carro/motorista se existir) e aplicar `<PhoneInput />`

- [ ] **T26.5** Em todos os componentes que exibem telefone (cards, listas, sidebar de detalhe): substituir exibição direta por `formatPhoneForDisplay(leader.phone)` / `formatPhoneForDisplay(car.driver_phone)`

## Testes manuais

- [ ] **T26.6** Abrir formulário de criação de líder → campo exibe `+55 ` fixo; digitar `49996574766` → formata para `49 99657-4766`
- [ ] **T26.7** Salvar → verificar no Supabase Dashboard que o campo armazenou `+5549996574766`
- [ ] **T26.8** Abrir edição de líder com número legado `04996574766` → exibido corretamente no input
- [ ] **T26.9** Verificar exibição nas listas: `49 996574766` (sem `+55`)
