# 015 — Polimento Responsivo e UX

## Contexto

Com todas as features funcionando, esta story foca em garantir que a experiência seja fluida e sem fricção em todos os dispositivos e resoluções. Erros de UX durante o evento podem comprometer toda a operação.

## Objetivo

Polir a experiência em todos os dispositivos, tratar edge cases, adicionar estados de loading/erro e garantir acessibilidade mínima.

## Problema

Features funcionais mas com UX fraca geram confusão durante o evento, quando não há tempo para explicações.

## Escopo

- Responsividade web: tablet (768px) e desktop (1280px+)
- Estados de loading e erro em todas as telas
- Estados vazios com microcopy adequado
- Animações de transição mínimas
- Tema rosa + dark mode aplicados consistentemente
- Mascote jacaré nos estados vazios
- Acessibilidade mínima: labels, contraste, tamanhos de toque

## Fora do escopo

- Dark/light mode toggle
- Animações elaboradas
- Internacionalização (além de pt-BR já implementado)

## Regras de negócio

- RN-15.1: Botões de ação críticos (despachar, atualizar status) devem ter mínimo 48px de altura
- RN-15.2: Estados de loading exibem skeleton ou spinner, nunca tela em branco
- RN-15.3: Erros exibem mensagem amigável em pt-BR, nunca stack trace ou mensagem técnica
- RN-15.4: Toast de sucesso desaparece em 3 segundos; erros persistem até fechamento manual

## Critérios de aceite

- [ ] Dashboard da Mesa Central funcional e utilizável em 768px (tablet)
- [ ] Formulário de solicitação utilizável em 768px
- [ ] Todos os estados de loading têm feedback visual
- [ ] Todas as telas têm estado vazio com mensagem contextual
- [ ] Todos os erros de rede exibem mensagem amigável com botão "Tentar novamente"
- [ ] Cores de status consistentes em toda a aplicação
- [ ] Mobile: toque responsivo em todos os botões (sem delay perceptível)
- [ ] Mobile: texto principal legível em Sun (modo externo, luz solar direta)
- [ ] Contraste de texto ≥ 4.5:1 em todos os elementos críticos

## Checklist técnico

### Web

- [ ] Auditar todos os breakpoints no Tailwind: `sm:`, `md:`, `lg:`
- [ ] Testar dashboard em viewport 768px e 1024px
- [ ] Skeleton loaders para `RequestsPanel`, `CarsPanel`, carregamento inicial do mapa
- [ ] `ErrorBoundary` em React para capturar erros não tratados
- [ ] Revisar todas as mensagens de erro para pt-BR amigável
- [ ] Verificar que `StatusBadge` usa as cores corretas em toda a app
- [ ] Adicionar `aria-label` em botões sem texto visível (ícones)

### Flutter

- [ ] Testar em telas 5.5" a 6.7" (Android) e 6.1" (iOS)
- [ ] Shimmer loading na `MissionsPage` enquanto carrega
- [ ] `SnackBar` de erro com botão "Tentar novamente" nos use cases com falha
- [ ] Verificar contraste de texto em fundo escuro com luz solar
- [ ] Testar orientação landscape
- [ ] Mascote jacaré no `NoMissionWidget` com assets/brand/

## Riscos

- Layout de três colunas no dashboard pode ser inutilizável em 768px sem refactor — planejar layout de abas para tablet

## Observações para code review

- Não usar `!important` no Tailwind — reorganizar classes se necessário
- No Flutter, evitar `setState` nos widgets de feature — usar Cubit
