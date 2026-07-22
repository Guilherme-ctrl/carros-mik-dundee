# Design System — Carros Mik Dundee

Derivado da identidade visual da logo **Mik Dundee 25 Anos**: cartoon bold, energia de evento, alta legibilidade operacional.

---

## 1. Princípios

| Princípio | Descrição |
|-----------|-----------|
| **Operacional primeiro** | Informação de status deve ser identificada em < 1 segundo. Sem ruído visual. |
| **Bold e direto** | Traço pesado, contraste alto — espelha o estilo cartoon da logo. |
| **Responsivo ao contexto** | Motorista em movimento vs. operador sentado: a hierarquia visual muda. |
| **Dark-native** | Ambiente de uso é campo/noite/sol. Fundo escuro como base. |

---

## 2. Paleta de Cores

### 2.1 Brand

| Token | Hex | Uso |
|-------|-----|-----|
| `brand-pink` | `#E91E8C` | Cor primária — extraída do fundo da logo |
| `brand-pink-dark` | `#B5146D` | Estados hover, pressed |
| `brand-pink-light` | `#FF4DB2` | Destaques, gradientes |
| `brand-pink-muted` | `#3D0A25` | Superfícies com tint primário |

```
brand-pink      ████████  #E91E8C
brand-pink-dark ████████  #B5146D
brand-pink-light████████  #FF4DB2
brand-pink-muted████████  #3D0A25
```

### 2.2 Neutrals (Dark Mode)

| Token | Hex | Uso |
|-------|-----|-----|
| `surface-0` | `#0D0D18` | Background base |
| `surface-1` | `#16162A` | Cards, bottom sheets |
| `surface-2` | `#21213A` | Input backgrounds, chips |
| `surface-3` | `#2D2D4E` | Hover states, dividers |
| `on-surface` | `#F2F2F2` | Texto primário |
| `on-surface-muted` | `#8A8AB0` | Labels, placeholders, secondary text |
| `on-surface-disabled` | `#44445A` | Estados desabilitados |

### 2.3 Status

| Token | Hex | Significado no produto |
|-------|-----|------------------------|
| `status-available` | `#22C55E` | Carro livre |
| `status-available-bg` | `#0D2E1A` | Fundo do badge Livre |
| `status-busy` | `#F59E0B` | Em missão |
| `status-busy-bg` | `#2E1F05` | Fundo do badge Em Missão |
| `status-unavailable` | `#EF4444` | Indisponível |
| `status-unavailable-bg` | `#2E0808` | Fundo do badge Indisponível |
| `status-pending` | `#60A5FA` | Solicitação aberta, aguardando |
| `status-pending-bg` | `#0A1829` | Fundo do badge Pendente |
| `status-done` | `#A78BFA` | Concluído |
| `status-done-bg` | `#150D2E` | Fundo do badge Concluído |

### 2.4 Semantic

| Token | Hex | Uso |
|-------|-----|-----|
| `error` | `#EF4444` | Erros de validação, falhas |
| `error-bg` | `#2E0808` | Background de mensagens de erro |
| `warning` | `#F59E0B` | Alertas, atenção |
| `success` | `#22C55E` | Confirmações, sucesso |
| `info` | `#60A5FA` | Informações neutras |

---

## 3. Tipografia

### 3.1 Fonte

| Papel | Família | Racional |
|-------|---------|----------|
| **Display / Brand** | `Poppins ExtraBold (800)` | Traço pesado e arredondado — ecoa o lettering da logo |
| **Headings** | `Poppins Bold (700)` | Continuidade do brand, hierarquia clara |
| **Body / UI** | `Inter Regular (400) / Medium (500)` | Máxima legibilidade para texto corrido e labels |
| **Mono** | `Fira Code Regular` | IDs de missão, timestamps |

### 3.2 Escala (rem base = 16px)

| Token | Size | Weight | Line-height | Uso |
|-------|------|--------|-------------|-----|
| `text-display` | 32px | 800 | 1.2 | Nome do app, splash |
| `text-h1` | 24px | 700 | 1.3 | Títulos de página |
| `text-h2` | 20px | 700 | 1.35 | Títulos de seção |
| `text-h3` | 17px | 600 | 1.4 | Subtítulos, card headers |
| `text-body-lg` | 16px | 400 | 1.5 | Texto de corpo principal |
| `text-body` | 14px | 400 | 1.5 | Labels, descrições |
| `text-body-sm` | 12px | 400 | 1.6 | Meta-info, timestamps |
| `text-caption` | 11px | 500 | 1.4 | Badges, chips, status |
| `text-button` | 14px | 600 | 1 | Rótulos de botão |
| `text-overline` | 11px | 700 (uppercase) | 1.6 | Categorias, labels seção |

---

## 4. Espaçamento

Grid de **4px**. Nunca use valores fora da escala.

| Token | Value | Uso típico |
|-------|-------|------------|
| `space-1` | 4px | Gaps mínimos entre ícone e label |
| `space-2` | 8px | Padding interno de chips e badges |
| `space-3` | 12px | Padding de inputs compactos |
| `space-4` | 16px | Padding padrão de cards, itens de lista |
| `space-5` | 20px | Padding horizontal de containers |
| `space-6` | 24px | Padding de sections, espaço entre cards |
| `space-8` | 32px | Gap entre blocos de conteúdo |
| `space-10` | 40px | Padding vertical de páginas |
| `space-12` | 48px | Separação entre seções grandes |
| `space-16` | 64px | Hero areas, splash |

---

## 5. Bordas e Raio

| Token | Value | Uso |
|-------|-------|-----|
| `radius-xs` | 4px | Tags inline, avatares quadrados |
| `radius-sm` | 8px | Inputs, botões compactos |
| `radius-md` | 12px | Cards padrão |
| `radius-lg` | 16px | Bottom sheets, modais |
| `radius-xl` | 24px | Cards hero, imagens |
| `radius-full` | 9999px | Badges de status, avatares circulares, FAB |

**Border width:**
- `border-default`: `1px solid surface-3`
- `border-emphasis`: `1px solid brand-pink`
- `border-error`: `1px solid error`

---

## 6. Sombras / Elevação

| Token | Valor | Uso |
|-------|-------|-----|
| `shadow-sm` | `0 1px 3px rgba(0,0,0,0.4)` | Cards em superfície base |
| `shadow-md` | `0 4px 12px rgba(0,0,0,0.5)` | Dropdowns, tooltips |
| `shadow-lg` | `0 8px 24px rgba(0,0,0,0.6)` | Bottom sheets, modais |
| `shadow-brand` | `0 4px 16px rgba(233,30,140,0.35)` | Botões primários, FAB — glow rosa |

---

## 7. Iconografia

- Biblioteca: **Material Symbols Rounded** (weight 400–600, optical size 24)
- Tamanhos: `16px` (inline), `20px` (UI padrão), `24px` (navegação), `32px` (empty states)
- Cor padrão: `on-surface-muted`
- Cor ativa/filled: `brand-pink` ou `on-surface`

Ícones-chave do produto:

| Contexto | Ícone |
|----------|-------|
| Missão ativa | `directions_car` |
| Localização | `location_on` |
| Missão concluída | `check_circle` |
| Notificação | `notifications` |
| Fila/Lista | `list_alt` |
| Usuário/Motorista | `person` |
| Mapa | `map` |
| WhatsApp share | `share` |
| Histórico | `history` |
| Urgente | `priority_high` |

---

## 8. Componentes

### 8.1 Botões

```
┌─ Primary (Filled) ────────────────────┐
│  Background: brand-pink               │
│  Text: white, text-button             │
│  Radius: radius-sm                    │
│  Padding: 14px 24px                   │
│  Shadow: shadow-brand                 │
│  Hover: brand-pink-dark               │
│  Height: 48px (mobile) / 40px (web)   │
└───────────────────────────────────────┘

┌─ Secondary (Outlined) ────────────────┐
│  Background: transparent              │
│  Border: 1.5px brand-pink             │
│  Text: brand-pink, text-button        │
│  Radius: radius-sm                    │
│  Height: 48px / 40px                  │
└───────────────────────────────────────┘

┌─ Ghost ───────────────────────────────┐
│  Background: transparent              │
│  Text: on-surface-muted               │
│  Hover: surface-2                     │
│  Radius: radius-sm                    │
└───────────────────────────────────────┘

┌─ Destructive ─────────────────────────┐
│  Background: error                    │
│  Text: white                          │
└───────────────────────────────────────┘

┌─ FAB (Mobile) ────────────────────────┐
│  Background: brand-pink               │
│  Icon: white 24px                     │
│  Size: 56px circular                  │
│  Shadow: shadow-brand                 │
└───────────────────────────────────────┘
```

### 8.2 Status Badge

```
┌─ Livre ─────┐   ┌─ Em Missão ────┐   ┌─ Indisponível ─┐
│ ● LIVRE     │   │ ● EM MISSÃO    │   │ ● INDISPONÍVEL │
│ bg:#0D2E1A  │   │ bg:#2E1F05     │   │ bg:#2E0808     │
│ text:#22C55E│   │ text:#F59E0B   │   │ text:#EF4444   │
│ radius-full │   │ radius-full    │   │ radius-full    │
│ p: 4px 10px │   │ p: 4px 10px   │   │ p: 4px 10px   │
└─────────────┘   └────────────────┘   └────────────────┘

Font: text-caption, uppercase, letter-spacing: 0.5px
Dot: 6px circle, cor = text color
```

### 8.3 Mission Card (Mobile — Driver)

```
┌──────────────────────────────────────┐
│  [●  EM MISSÃO]          10:34       │
│                                      │
│  Rua XV de Novembro, 230             │  ← text-h2
│  Centro — Blumenau/SC                │  ← text-body, muted
│                                      │
│  Buscar troféu e entregar na         │  ← text-body-lg
│  Mesa 7 — urgente                    │
│                                      │
│  ────────────────────────────────    │
│  [  MAPS  ]    [ CONCLUIR  ]         │  ← botões
└──────────────────────────────────────┘
Background: surface-1
Border-radius: radius-lg
Padding: space-4 (16px)
Shadow: shadow-md
```

### 8.4 Car Status Card (Web — Dashboard)

```
┌──────────────────────────────────────┐
│  👤  João Silva          [● LIVRE]   │
│  Carro #03 · Gol Branco              │
│  Última posição: há 2 min            │
│                                      │
│  [  DESPACHAR  ]                     │
└──────────────────────────────────────┘
Width: 280px (sidebar list)
Background: surface-1
Border: border-default
Radius: radius-md
```

### 8.5 Inputs

```
┌──────────────────────────────────────┐
│  Endereço de destino                 │  ← label: text-body, muted
│ ┌────────────────────────────────┐   │
│ │  Rua XV de Novembro, 230       │   │  ← text-body
│ └────────────────────────────────┘   │
└──────────────────────────────────────┘
Background: surface-2
Border: border-default
Border-focus: border-emphasis (brand-pink, 2px)
Radius: radius-sm
Height: 48px (mobile) / 40px (web)
Padding: 12px 16px
```

### 8.6 Bottom Navigation (Mobile)

```
┌──────────────────────────────────────┐
│  [missions]  [notifications]         │
│  Missões     Avisos                  │
│  (ativo)     (inativo)               │
└──────────────────────────────────────┘
Background: surface-1
Border-top: border-default
Ativo: ícone brand-pink + label brand-pink
Inativo: ícone on-surface-muted + label on-surface-muted
Height: 64px + safe area
```

### 8.7 Snackbar / Toast

```
┌──────────────────────────────────────┐
│  ✓  Missão concluída com sucesso     │  ← success
│  ✕  Email ou senha inválidos         │  ← error
│  ℹ  Nova missão atribuída            │  ← info (brand-pink)
└──────────────────────────────────────┘
Background: surface-3
Radius: radius-sm
Padding: space-3 space-4
Duration: 3s
Position: bottom (mobile) / top-right (web)
```

### 8.8 Empty State

```
        [ícone 48px, on-surface-muted]

         Nenhuma missão ativa

     Aguardando atribuição da Mesa Central

Background: transparente
Ícone: on-surface-disabled
Título: text-h3, on-surface-muted
Subtítulo: text-body, on-surface-disabled
```

---

## 9. Motion

| Uso | Duração | Easing |
|-----|---------|--------|
| Micro (badge, ripple) | 100ms | ease-out |
| Transição padrão (modal, card) | 200ms | ease-in-out |
| Bottom sheet | 300ms | cubic-bezier(0.2, 0, 0, 1) |
| Page transition | 250ms | ease-in-out |
| Status pulse (em missão) | 1500ms | ease-in-out, infinite |

**Regra:** Não use animações > 400ms em contexto operacional. O motorista precisa de feedback imediato.

---

## 10. Implementação Flutter

### 10.1 Estrutura de arquivos sugerida

```
mobile/lib/core/design/
├── app_colors.dart       ← todos os tokens de cor
├── app_text_styles.dart  ← escala tipográfica
├── app_spacing.dart      ← tokens de espaço
├── app_theme.dart        ← ThemeData completo (dark)
└── widgets/
    ├── status_badge.dart
    ├── mission_card.dart
    ├── app_button.dart
    └── app_text_field.dart
```

### 10.2 AppColors (referência)

```dart
class AppColors {
  // Brand
  static const brandPink      = Color(0xFFE91E8C);
  static const brandPinkDark  = Color(0xFFB5146D);
  static const brandPinkLight = Color(0xFFFF4DB2);
  static const brandPinkMuted = Color(0xFF3D0A25);

  // Surfaces
  static const surface0       = Color(0xFF0D0D18);
  static const surface1       = Color(0xFF16162A);
  static const surface2       = Color(0xFF21213A);
  static const surface3       = Color(0xFF2D2D4E);

  // On-surface
  static const onSurface        = Color(0xFFF2F2F2);
  static const onSurfaceMuted   = Color(0xFF8A8AB0);
  static const onSurfaceDisabled= Color(0xFF44445A);

  // Status
  static const statusAvailable    = Color(0xFF22C55E);
  static const statusAvailableBg  = Color(0xFF0D2E1A);
  static const statusBusy         = Color(0xFFF59E0B);
  static const statusBusyBg       = Color(0xFF2E1F05);
  static const statusUnavailable  = Color(0xFFEF4444);
  static const statusUnavailableBg= Color(0xFF2E0808);
  static const statusPending      = Color(0xFF60A5FA);
  static const statusPendingBg    = Color(0xFF0A1829);
  static const statusDone         = Color(0xFFA78BFA);
  static const statusDoneBg       = Color(0xFF150D2E);
}
```

### 10.3 ThemeData (referência)

```dart
ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.dark(
    primary: AppColors.brandPink,
    onPrimary: Colors.white,
    surface: AppColors.surface1,
    onSurface: AppColors.onSurface,
    error: Color(0xFFEF4444),
  ),
  scaffoldBackgroundColor: AppColors.surface0,
  cardColor: AppColors.surface1,
  // FilledButton → brand-pink + shadow-brand
  // TextTheme → Poppins + Inter via google_fonts
)
```

---

## 11. Implementação Web (React + Tailwind)

### 11.1 tailwind.config.ts (tokens)

```ts
colors: {
  brand: {
    pink:       '#E91E8C',
    'pink-dark':'#B5146D',
    'pink-light':'#FF4DB2',
    'pink-muted':'#3D0A25',
  },
  surface: {
    0: '#0D0D18',
    1: '#16162A',
    2: '#21213A',
    3: '#2D2D4E',
  },
  status: {
    available:   '#22C55E',
    busy:        '#F59E0B',
    unavailable: '#EF4444',
    pending:     '#60A5FA',
    done:        '#A78BFA',
  },
},
fontFamily: {
  display: ['Poppins', 'sans-serif'],
  body:    ['Inter', 'sans-serif'],
},
```

---

## 12. Acessibilidade

| Contraste mínimo | Contexto |
|------------------|----------|
| 4.5:1 | Texto body em qualquer fundo |
| 3:1 | Texto grande (≥18px bold), ícones UI |

**Checklist:**
- [ ] `brand-pink` sobre `surface-0`: ratio ≈ 5.2:1 ✓
- [ ] `on-surface-muted` sobre `surface-1`: ratio ≈ 4.6:1 ✓
- [ ] Status badges: ratio interno ≥ 4.5:1 ✓
- [ ] Nunca usar cor como único diferenciador de status — sempre acompanhar com texto ou ícone
- [ ] Touch targets mínimos: 44×44px (iOS HIG / Material 3)
- [ ] Suporte a Dynamic Type no Flutter (textScaler)

---

## 13. Checklist de Uso

**Ao criar uma nova tela:**
- [ ] Fundo da página: `surface-0`
- [ ] Cards e containers: `surface-1`
- [ ] Inputs: `surface-2`
- [ ] CTA principal: `FilledButton` com `brand-pink`
- [ ] Status sempre com badge colorido + label em texto
- [ ] Espaçamento somente com tokens `space-*`
- [ ] Tipografia somente com tokens `text-*`
- [ ] Não criar novas cores sem adicionar ao `AppColors`
