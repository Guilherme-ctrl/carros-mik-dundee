# 026 — Máscara e Padronização de Telefone com +55

## Contexto

O spec 004 (RN-04.5) define que telefone é "armazenado sem formatação (apenas dígitos)". Na prática, isso levou a números salvos em formatos variados: `04996574766` (com zero de discagem), `49996574766` (sem código de país), `+5549996574766` (com código). Quando esses números são usados para abrir WhatsApp (spec 025) ou exibidos nos cards, o resultado é incorreto — como ilustrado na imagem da discagem mostrando `049 96574-766`.

## Objetivo

Padronizar o campo de telefone nos formulários web com prefixo `+55` pré-fixado, máscara de entrada e regra clara de armazenamento e exibição.

## Problema

Sem máscara, qualquer número pode ser cadastrado em qualquer formato. O usuário que digita com zero na frente do DDD (`049`) gera um número inválido para WhatsApp e exibição incorreta na interface.

## Escopo

- Formulários web de cadastro e edição de **líderes** (`LeaderFormModal`)
- Formulários web de cadastro e edição de **motoristas** (se existir campo telefone em driver/car forms)
- Máscara no input, padronização de armazenamento e formato de exibição

## Fora do escopo

- Migração retroativa de dados existentes no banco (tratar via utilitário defensivo, não migration)
- Formulário no app Flutter (motoristas se cadastram pelo admin web)
- Validação de número ativo (Twilio, etc.)

## Regras de negócio

- RN-26.1: Input de telefone exibe prefixo `+55` fixo e não editável; o usuário digita apenas o DDD e o número
- RN-26.2: Máscara de entrada: `+55 DD DDDDD-DDDD` (9 dígitos) ou `+55 DD DDDD-DDDD` (8 dígitos) — detectar automaticamente pelo comprimento
- RN-26.3: Armazenamento: `+55DDDXXXXXXXXX` sem espaços, traços ou parênteses (ex: `+5549996574766`)
- RN-26.4: Exibição (leitura): `DDD XXXXXXXXX` sem o `+55` (ex: `49 996574766`)
- RN-26.5: O campo não aceita letras ou caracteres especiais; apenas dígitos após o `+55`
- RN-26.6: Validação mínima: DDD (2 dígitos) + número (8 ou 9 dígitos) = 10 ou 11 dígitos totais após o `+55`

## Critérios de aceite

- [ ] Input de telefone exibe `+55` como prefixo fixo; cursor começa após o `+55`
- [ ] Digitar `49996574766` formata automaticamente para `+55 49 99657-4766`
- [ ] Tentar digitar letra ou caractere especial após o `+55`: ignorado
- [ ] Salvar formulário: banco recebe `+5549996574766`
- [ ] Exibição nas listas e cards: `49 996574766` (sem `+55`)
- [ ] Campo com número antigo em formato incorreto (ex: `04996574766`): ao editar, prefixo `+55` já aplicado; usuário corrige os dígitos manualmente
- [ ] Formulário não submete com menos de 10 dígitos após o `+55`

## Checklist técnico

### React

- [ ] Criar utilitário `web/src/shared/utils/phone.ts` com:
  - `formatPhoneForStorage(raw: string): string` — strip não-dígitos, adicionar `+55` se não existir, retornar `+55DDDXXXXXXXXX`
  - `formatPhoneForDisplay(stored: string): string` — remover `+55`, retornar `DDD XXXXXXXXX`
  - `stripPhonePrefix(stored: string): string` — retornar apenas os dígitos após `+55` para popular o input
- [ ] Criar componente `PhoneInput.tsx` em `web/src/shared/components/`:
  - Prefixo `+55 ` renderizado como texto estático à esquerda do input (não editável)
  - Input aceita apenas dígitos; `onChange` aplica máscara progressiva: `DD DDDDD-DDDD`
  - Props: `value: string` (formato armazenado `+55...`), `onChange: (stored: string) => void`
  - `onChange` converte para formato de armazenamento antes de repassar
- [ ] Substituir campos `<input type="tel">` existentes no `LeaderFormModal.tsx` por `<PhoneInput />`
- [ ] Verificar se há campo de telefone em formulários de carro/motorista e aplicar o mesmo componente
- [ ] Atualizar exibição de telefone nas listas e cards para usar `formatPhoneForDisplay()`

## Riscos

- Dados existentes no banco em formato incorreto continuarão incorretos até que o usuário edite — documentar nas observações de code review
- Máscara com 8 vs 9 dígitos pode confundir usuários com números fixos — focar em celular (9 dígitos) como caso principal, mas suportar 8

## Observações para code review

- `formatPhoneForStorage` deve ser defensivo: remover zero à frente do DDD se presente (ex: `049` → `49`)
- O `PhoneInput` não deve mutar o valor de `value` internamente — apenas formatar o texto exibido; o estado controlado fica no formulário pai
- Dados legados (sem `+55` ou com zero) continuarão no banco; `formatPhoneForDisplay` deve lidar com eles graciosamente — se não começar com `+55`, exibir como recebido
