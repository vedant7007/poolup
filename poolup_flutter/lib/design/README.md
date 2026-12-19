# PoolUp design system

Imports for a screen:

```dart
import '../design/metro.dart';     // components + legacy kit (M, Enter, MetroLine…)
import '../theme/app_theme.dart';  // PoolUpColors, AppText, Gap, Motion
```

`metro.dart` re-exports `components.dart`; don't import both.

Design canvas is 390x844. On wide browsers the app sits in a 430 x min(viewport, 900)
frame (`ResponsiveMobileFrame`), and `MediaQuery.size` reports the frame size.

## Colour: `PoolUpColors` (alias `M`)

Static getters over the active palette (light is the default; dark = "Metro Night").
Read them in `build`, since the tree rebuilds on theme switch.

| Token | Light | Dark | Use |
|---|---|---|---|
| `background` | #FAFAF7 | #0A0D14 | screen bg |
| `card` (`surface`) | #FFFFFF | #121826 | cards, sheets, nav |
| `raised` | #F3F3EF | #1A2233 | inset fills, tracks, inputs |
| `cardBorder` (`border`) | #ECECE6 | #263047 | 1px borders, dividers |
| `ink` (`textPrimary`) | #0B0D12 | #F4F1EA | main text |
| `secondary` (`textSecondary`) | #5B6170 | #B8BFCC | supporting text |
| `muted` (`textMuted`) | #8A8F9A | #8A94A8 | hints, disabled, inactive icons |
| `primary` (`primaryGreen`) | #16A34A | #C6FF3D | primary action **fill** |
| `primaryPressed` | #15803D | #A8E01F | pressed fill |
| `onPrimary` (`onLime`) | white | #0A0D14 | text/icon on primary |
| `primaryInk` (`limeInk`) | #15803D | #C6FF3D | primary-coloured text, icons, rings |
| `primaryGreenSoft` | #DCFCE7 | #1E2814 | soft green fill |
| `accent` / `onAccent` | #C6FF3D / ink | same | lime highlight: small fills behind dark text only |
| `streakOrange` | #EA580C | #FF7A3D | streak **text/icons** |
| `streakFill` | #F97316 | #F97316 | streak fills |
| `streakOrangeSoft` | #FFEDD5 | #2A1A12 | soft orange fill |
| `danger` / `dangerSoft` | #DC2626 / #FEE2E2 | #F87171 / #2A1416 | errors |
| `info` | #0284C7 | #38BDF8 | info |
| `warning` | #D97706 | #FBBF24 | warning |
| `success` / `successInk` | = primary / primaryInk | | |

Shadows: `M.cardShadow` (alias `softShadow`): a soft 2-layer shadow in light, none in dark.
`M.limeGlow` is a faint 12px glow in dark and falls back to the card shadow in light. Use it on
at most one hero element. `M.isDark` is available for one-off branches.

Rules: text uses `ink`/`secondary`/`muted` or an `*Ink` colour, never a fill colour
(e.g. no `primary` text in light). In light mode lime (`accent`) only goes behind dark text.

## Type: `AppText` (Inter, letter-spacing 0)

| Helper | Size/line, weight | TextTheme slot |
|---|---|---|
| `AppText.display(context)` | 34/40 w700 | `displaySmall` |
| `AppText.title(context)` | 22/28 w600 | `titleLarge` |
| `AppText.headline(context)` | 17/24 w600 | `titleMedium` |
| `AppText.body(context)` | 15/22 w400 | `bodyLarge` |
| `AppText.label(context)` | 13/18 w500 | `labelLarge` |
| `AppText.caption(context)` | 12/16 w400, secondary | `bodySmall` |
| `AppText.sectionLabel(context)` | 11 w600 +0.6, secondary. Write the text in CAPS | `labelSmall` |
| `AppText.heroNumber(size: 48, color:)` | Unbounded w700, tabular | 1–2 hero numbers per screen only |

Tint with `.copyWith(color: M.secondary)`. Legacy helpers still work and now follow the
scale: `displayStyle(size)` (Unbounded only if size ≥ 40, else Inter w700), `heading(size)`
(Inter w600), `overline()` (= sectionLabel). Prefer `AppText` in new code. Don't use Space
Grotesk, JetBrains Mono or Plus Jakarta.

## Spacing and shape: `Gap`

`Gap.s4 s8 s12 s16 s24 s32` (4pt grid) · `Gap.screen` 20 (side padding) · `Gap.cardRadius` 20 ·
`Gap.buttonHeight` 52 · `Gap.buttonRadius` 14 · `Gap.minTap` 48 · `Gap.navHeight` 64.
Spacing between cards: 12. Between sections: 24. Inside cards: 16.

## Motion: `Motion`

`Motion.fast` 150ms (press), `Motion.medium` 250ms, `Motion.slow` 300ms, `Motion.curve` easeOutCubic.
Nothing loops forever. Page transitions (fade + 8px rise) are already set in both themes.
Respect `reduceMotion(context)`.

- `Enter(index: i, child:)`: fade + 8px rise, 250ms, 40ms stagger per index (capped at 6).
- `AnimatedIntCounter` / `AnimatedDoubleCounter` (widgets/motion_widgets.dart): count-up for streak/points.

## Components (`lib/design/components.dart`)

| Widget | Notes |
|---|---|
| `AppScaffold(title:, actions:, children:, bottom:, onRefresh:, showBack:)` | Transparent scaffold + optional AppBar + ListView with 20px sides and 32 bottom. `bottom` pins e.g. a PrimaryButton above the safe area. The tab nav is a real NavigationBar, so content is never hidden behind it. |
| `AppCard(child:, padding: 16, highlight:, color:, borderColor:, onTap:)` | radius 20. Light: white + border + soft shadow. Dark: surface + hairline. `highlight` gives a primary border for the one hero card. |
| `PrimaryButton(label:, onPressed:, icon:, loading:, color:, foreground:)` | Full width, 52 high, radius 14, spinner while loading, 0.98 press scale. `color: M.danger` for destructive actions. |
| `SecondaryButton(label:, onPressed:, icon:, color:)` | Outlined, same size. |
| `TextLink('See all', onTap:, icon:)` | primaryInk text button, 48 tap target. |
| `StatTile(label:, value:, icon:, color:, card: true, onTap:)` | Value in title style + caption label. |
| `SectionHeader('Title', actionLabel:, onAction:, caps: false)` | 48 high row. |
| `StatusChip('Verified', color: M.info, icon:)` | Tinted pill. Pass an ink-strength colour. |
| `AvatarInitials('Asha Rao', size: 40, color:)` | |
| `ProgressBar(value: 0.4, height: 8, color:, trackColor:)` | Animates changes over 300ms. |
| `ListRow(title:, subtitle:, icon:, leading:, trailing:, onTap:, destructive:)` | ≥48px (56 with subtitle). Chevron added automatically when tappable. |
| `PressScale(onTap:, child:)` | 0.98 press feedback for custom tappables. |

Material widgets (`ElevatedButton`, `FilledButton`, `OutlinedButton`, `TextButton`, `TextField`,
`Card`, dialogs, sheets, snackbars, `NavigationBar`) are themed to match, so plain Material works too.

## Legacy kit (`metro.dart`): kept so old screens compile

`HairCard` delegates to `AppCard` (`glow` maps to `highlight`), `LimeButton` to `PrimaryButton`, and
`SignalChip` to `StatusChip`. Prefer the new names.
`MetroLine(stations:, lit:)` is a static track with a one-time 600ms draw-in (`glyph`/`moving` are ignored).
`ExtrudedNumber` is a static orange hero number (flat in light, one depth layer in dark).
`MetroBackground` is plain in light and a faint dot grid in dark. It's applied by the shell, so
screens shouldn't add it. `PoolUpMark` is the logo. `PulsingFlame` is now a static flame icon.

## Theme

`themeModeProvider` (providers/app_providers.dart) persists 'poolup_theme' and defaults to
light. Profile offers System/Light/Dark, and Home has a 48px sun/moon icon button.
