# RISE Themes — Design Spec
_2026-05-13_

## Overview

Add 4 selectable colour themes to the RISE app. Theme is persisted to UserDefaults and applied across all views. A named-list picker is added to SettingsView.

## Themes

| Key | Display Name | Style |
|-----|-------------|-------|
| `r2d2` | R2D2 | Light blue gradient background, blue timer |
| `enterprise` | Enterprise | Light slate gradient background, dark grey timer |
| `yoda` | Yoda | Light green gradient background, green timer |
| `pikachu` | Pikachu | Dark charcoal background, yellow timer |

Default theme: `r2d2`.

## Colours per Theme

### R2D2
- Background: `#eff6ff` → `#dbeafe`
- Timer: `#1d4ed8`
- Progress: `#3b82f6` → `#93c5fd`
- Secondary text: `#6b7280`
- Button tint: `#1d4ed8` at 10% opacity
- Dark mode: false

### Enterprise
- Background: `#f8fafc` → `#f1f5f9`
- Timer: `#0f172a`
- Progress: `#334155` → `#94a3b8`
- Secondary text: `#94a3b8`
- Button tint: `#0f172a` at 6% opacity
- Dark mode: false

### Yoda
- Background: `#f0fdf4` → `#dcfce7`
- Timer: `#15803d`
- Progress: `#16a34a` → `#86efac`
- Secondary text: `#6b7280`
- Button tint: `#16a34a` at 10% opacity
- Dark mode: false

### Pikachu
- Background: `#1c1917` → `#292524`
- Timer: `#fde047`
- Progress: `#fde047` → `#fef08a`
- Secondary text: `rgba(255,255,255,0.35)`
- Button tint: `#fde047` at 12% opacity
- Dark mode: true

## Architecture

### New: `AppTheme.swift`
- `enum AppTheme: String, CaseIterable` — cases `.r2d2`, `.enterprise`, `.yoda`, `.pikachu`
- `var displayName: String` — human-readable name
- `var colors: ThemeColors` — returns the theme's colour set

### New: `ThemeColors.swift`
- `struct ThemeColors` with fields:
  - `backgroundStart: Color`
  - `backgroundEnd: Color`
  - `timerColor: Color`
  - `progressStart: Color`
  - `progressEnd: Color`
  - `secondaryText: Color`
  - `buttonTint: Color`
  - `isDark: Bool`

### Modified: `TimerViewModel.swift`
- Add `theme: AppTheme` computed var — reads/writes UserDefaults key `"appTheme"`, default `.r2d2`
- Add `setTheme(_ theme: AppTheme)` method

### Modified: `SettingsView.swift`
- Add theme picker above interval/duration rows
- Named list style: each row has a colour swatch (16×16 gradient preview) + theme name
- Selected theme highlighted with accent border and bold text
- Tapping a row calls `vm.setTheme(_:)` immediately (no Done required)

### Modified: All views (`ReadyView`, `IdleView`, `AlertView`, `StandingView`)
- Replace all hardcoded colours with `vm.theme.colors.*`
- Background uses `LinearGradient(colors: [colors.backgroundStart, colors.backgroundEnd])`
- Timer text uses `colors.timerColor`
- Progress bar uses `colors.progressStart` (tint)
- Secondary labels use `colors.secondaryText`
- Buttons use `colors.buttonTint`

## Persistence

UserDefaults key `"appTheme"` stores the raw `String` value of `AppTheme`. On init, `TimerViewModel` reads this key; if absent or unrecognised, defaults to `.r2d2`.

## Settings View Layout

```
┌─────────────────────────────────┐
│ Theme                           │
│ ┌──────────────────────────────┐ │
│ │ 🔵 R2D2          (selected) │ │
│ │ ⚪ Enterprise               │ │
│ │ 🟢 Yoda                     │ │
│ │ 🟡 Pikachu                  │ │
│ └──────────────────────────────┘ │
│ Sit interval        [45] min    │
│ Stand duration       [5] min    │
│                  Cancel | Done  │
└─────────────────────────────────┘
```

SettingsView height increases from 120 to 240 to accommodate the picker.
