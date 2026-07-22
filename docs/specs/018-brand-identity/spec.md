# 018 — Identidade Visual (Mascote Jacaré)

## Contexto

O projeto possui um mascote oficial — o jacaré (`jacare.svg`) — com fundo rosa (#ffe4f1) e corpo verde (#00b66b), cores que já fazem parte do design system. Até agora o mascote não aparece em nenhuma tela; os pontos de entrada exibem apenas texto ou ícones genéricos.

## Objetivo

Aplicar a logo/mascote jacaré nos pontos de maior visibilidade e impacto do app mobile e do painel web, reforçando a identidade visual do evento.

## Problema

Sem o mascote visível, a experiência não transmite a personalidade do evento. Telas de entrada (login, splash) e de estado vazio são oportunidades desperdiçadas de identidade.

## Escopo

**Web (React/Tailwind)**
- Login page: substituir o ícone genérico de carro pelo mascote
- Sidebar: exibir logo acima do texto "Mesa Central"

**Mobile (Flutter)**
- Splash page: centralizar o mascote enquanto carrega a sessão
- Login page: exibir o mascote acima do formulário
- Drawer lateral: logo no cabeçalho (header) do Drawer
- `NoMissionWidget`: mascote no estado vazio ("Aguardando tiro...")

## Fora do escopo

- Geração de ícones de app (launcher icons) — requer pipeline separado (`flutter_launcher_icons`)
- Animação do mascote (ex.: piscar, balançar)
- Versão dark/light da logo
- Favicon e PWA icons do painel web

## Regras de negócio

- RN-18.1: O arquivo fonte é `jacare.svg` na raiz do repositório; deve ser copiado para `mobile/assets/brand/jacare.svg` e `web/public/jacare.svg` sem modificação
- RN-18.2: No Flutter, o SVG deve ser renderizado via `flutter_svg` (`SvgPicture.asset`); não converter para PNG
- RN-18.3: No web, usar `<img src="/jacare.svg" />` — não inlinar o SVG no JSX para não poluir o código
- RN-18.4: Tamanhos mínimos de renderização: 80×40 px (web sidebar), 120×60 px (web login), 100×50 px (mobile drawer), 160×80 px (mobile login/splash/empty state)
- RN-18.5: O mascote não deve ter `alt` vazio — usar `alt="Jacaré Mik Dundee"` no web e `semanticsLabel` no Flutter
- RN-18.6: A logo não substitui texto de contexto; título e subtítulo devem permanecer junto ao mascote

## Critérios de aceite

- [ ] `jacare.svg` disponível em `mobile/assets/brand/jacare.svg` e referenciado no `pubspec.yaml`
- [ ] `jacare.svg` disponível em `web/public/jacare.svg`
- [ ] Web — Login: mascote visível acima do card de formulário, centralizando na tela
- [ ] Web — Sidebar: mascote visível no topo, acima do texto "Mesa Central"
- [ ] Mobile — Splash: mascote centralizado na tela de carregamento, fundo escuro, tamanho 160×80 px
- [ ] Mobile — Login: mascote acima do formulário, tamanho 160×80 px
- [ ] Mobile — Drawer: mascote no `DrawerHeader`, tamanho 100×50 px
- [ ] Mobile — `NoMissionWidget`: mascote acima do texto "Aguardando tiro...", substituindo o ícone genérico de carro
- [ ] Nenhuma tela exibe o mascote distorcido (respeitar proporção 2:1 do viewBox)

## Checklist técnico

### Preparação de assets

- [ ] Copiar `jacare.svg` → `mobile/assets/brand/jacare.svg`
- [ ] Copiar `jacare.svg` → `web/public/jacare.svg`
- [ ] Adicionar `flutter_svg: ^2.x` ao `mobile/pubspec.yaml`
- [ ] Declarar `assets/brand/` no bloco `flutter.assets` do `pubspec.yaml`

### Web

- [ ] `LoginPage.tsx`: substituir o bloco `<svg>` genérico por `<img src="/jacare.svg" alt="Jacaré Mik Dundee" className="w-32 h-auto" />`
- [ ] `Sidebar.tsx`: adicionar `<img src="/jacare.svg" ... className="w-20 h-auto" />` acima do `<span>Mesa Central</span>` no cabeçalho

### Mobile

- [ ] `SplashPage`: envolver conteúdo em `Center` + `Column`, adicionar `SvgPicture.asset('assets/brand/jacare.svg', width: 160)` antes do `CircularProgressIndicator`
- [ ] `LoginPage`: adicionar `SvgPicture.asset('assets/brand/jacare.svg', width: 160)` no topo do formulário, substituindo ou complementando o título atual
- [ ] `MissionsPage` drawer `DrawerHeader`: substituir texto "Carros\nMik Dundee" por `SvgPicture.asset('assets/brand/jacare.svg', width: 100)` + texto abaixo
- [ ] `NoMissionWidget`: substituir `Icon(Icons.directions_car_outlined, size: 56)` por `SvgPicture.asset('assets/brand/jacare.svg', width: 160)`

## Riscos

- `flutter_svg` pode exigir `flutter pub get` e rebuild completo; testar em Android e iOS
- SVG usa `linearGradient` com `id="g"` — se múltiplas instâncias forem renderizadas na mesma página web, IDs duplicados podem causar falha no gradiente; usar `<img>` em vez de inline SVG evita isso (RN-18.3)

## Observações para code review

- Não hardcodar dimensões em pixels no Flutter; usar `width:` do `SvgPicture` com proporção livre (`height` omitido para manter aspect ratio)
- No Tailwind, preferir `w-20 h-auto` ou `w-32 h-auto` — nunca fixar altura separadamente
- Verificar que o mascote não some em modo de alto contraste (acessibilidade do SO)
