# Tasks — 018 Identidade Visual (Mascote Jacaré)

## Preparação de assets

- [ ] **T18.1** Copiar `jacare.svg` da raiz do repositório para `mobile/assets/brand/jacare.svg`
- [ ] **T18.2** Copiar `jacare.svg` da raiz do repositório para `web/public/jacare.svg`
- [ ] **T18.3** Adicionar `flutter_svg: ^2.x` ao `mobile/pubspec.yaml` e rodar `flutter pub get`
- [ ] **T18.4** Declarar `assets/brand/` no bloco `flutter > assets` do `mobile/pubspec.yaml`

## Web

- [ ] **T18.5** `LoginPage.tsx`: substituir o bloco `<svg>` genérico de carro por `<img src="/jacare.svg" alt="Jacaré Mik Dundee" className="w-32 h-auto" />`
- [ ] **T18.6** `Sidebar.tsx`: adicionar `<img src="/jacare.svg" alt="Jacaré Mik Dundee" className="w-20 h-auto mb-2" />` acima do `<span>Mesa Central</span>` no cabeçalho

## Mobile

- [ ] **T18.7** `SplashPage`: adicionar `SvgPicture.asset('assets/brand/jacare.svg', width: 160, semanticsLabel: 'Jacaré Mik Dundee')` centralizado acima do `CircularProgressIndicator`
- [ ] **T18.8** `LoginPage`: adicionar `SvgPicture.asset('assets/brand/jacare.svg', width: 160, semanticsLabel: 'Jacaré Mik Dundee')` no topo do formulário, substituindo ou complementando o título atual
- [ ] **T18.9** `MissionsPage` — drawer `DrawerHeader`: substituir texto "Carros\nMik Dundee" por `SvgPicture.asset('assets/brand/jacare.svg', width: 100)` seguido do texto abaixo
- [ ] **T18.10** `NoMissionWidget`: substituir `Icon(Icons.directions_car_outlined, size: 56)` por `SvgPicture.asset('assets/brand/jacare.svg', width: 160, semanticsLabel: 'Jacaré Mik Dundee')`

## Validação

- [ ] **T18.11** Verificar proporção 2:1 em todos os pontos (sem distorção) — conferir em dispositivo Android e iOS
- [ ] **T18.12** Verificar que no web a logo não apresenta gradiente quebrado (IDs duplicados) ao ter múltiplas instâncias renderizadas na mesma página
- [ ] **T18.13** Testar carregamento do SVG em modo offline no Flutter (asset local, não deve falhar)
