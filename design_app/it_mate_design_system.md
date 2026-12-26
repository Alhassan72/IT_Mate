---
name: "IT Mate – مساعدي التقني"
description: "Mobile-first, full-RTL Arabic design system for IT Mate, a personal Help Desk support assistant for Android and iOS."
---

## Overview

**IT Mate – مساعدي التقني** is a mobile-first, full-RTL Arabic productivity application built for Help Desk technicians and IT support specialists. The interface prioritizes clarity under pressure: crisp white cards rest on a cool light-gray canvas, anchored by authoritative Dark Navy (`#172B4D`) for primary structure and vibrant Blue (`#3478F6`) for interactive focus and quick actions. Every layout is designed exclusively for smartphone displays with comfortable touch targets, modular bottom navigation, and zero desktop chrome.

## Colors

The palette pairs a grounded **Dark Navy** primary with an energetic **Blue** secondary accent over a clean **Light Gray** (`#F5F7FA`) canvas and **White** (`#FFFFFF`) elevated cards. Semantic status colors—Soft Green for success/resolved states and Soft Orange for warnings/attention—are reserved strictly for status indicators and feedback.

- **Primary (`#172B4D`):** Anchors primary headers, key CTAs, and active navigation states.
- **Secondary (`#3478F6`):** Highlights interactive links, floating action triggers, and IP copy accents.
- **Surface & Background (`#F5F7FA` / `#FFFFFF`):** Provides high-legibility separation between the app canvas and modular cards.

```yaml
colors:
  brand-navy: "#172B4D"
  brand-blue: "#3478F6"
  success: "#16A34A"
  on-success: "#272727"
  success-container: "#DCFCE7"
  on-success-container: "#166534"
  warning: "#EA580C"
  on-warning: "#212121"
  warning-container: "#FFEDD5"
  on-warning-container: "#9A3412"
  light:
    primary: "#172B4D"
    on-primary: "#FFFFFF"
    primary-container: "#D7E2FF"
    on-primary-container: "#041B3C"
    secondary: "#0055C7"
    on-secondary: "#FFFFFF"
    secondary-container: "#EBF2FF"
    on-secondary-container: "#002C6F"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#F5F7FA"
    on-background: "#1E293B"
    surface: "#F5F7FA"
    on-surface: "#1E293B"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F8FAFC"
    surface-container: "#EFF2F6"
    surface-container-high: "#E2E8F0"
    surface-container-highest: "#CBD5E1"
    on-surface-variant: "#475569"
    outline: "#64748B"
    outline-variant: "#E2E8F0"
  dark:
    primary: "#B4C7F1"
    on-primary: "#172B4D"
    primary-container: "#243B61"
    on-primary-container: "#D7E2FF"
    secondary: "#86A9FF"
    on-secondary: "#002C6F"
    secondary-container: "#00419C"
    on-secondary-container: "#D9E2FF"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#0F172A"
    on-background: "#F1F5F9"
    surface: "#0F172A"
    on-surface: "#F1F5F9"
    surface-container-lowest: "#1E293B"
    surface-container-low: "#1E293B"
    surface-container: "#273549"
    surface-container-high: "#334155"
    surface-container-highest: "#475569"
    on-surface-variant: "#94A3B8"
    outline: "#64748B"
    outline-variant: "#334155"
```

## Typography

**IBM Plex Sans Arabic** serves both headlines and body copy, delivering crisp geometric Arabic letterforms with balanced counters and high legibility on smartphone screens. **IBM Plex Mono** is used for IP addresses, machine names, and technical identifiers, always rendered `dir="ltr"` inside `tabular-nums` containers so numeric octets align cleanly within RTL cards.

```yaml
typography:
  display-lg:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 34px
    fontWeight: 700
    lineHeight: 42px
    letterSpacing: 0px
  display-lg-mobile:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 26px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: 0px
  headline-lg:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 22px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: 0px
  headline-md:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: 0px
  title-md:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  body-lg:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  label-lg:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  label-md:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0px
  label-sm:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0px
  mono-md:
    fontFamily: "IBM Plex Mono"
    fontSize: 13px
    fontWeight: 500
    lineHeight: 18px
    letterSpacing: 0px
```

## Layout & Spacing

All screens target a `390px` mobile-first smartphone viewport with `dir="rtl"` set on `<html>`. A fluid single-column or 2-column compact grid sits inside `16px` horizontal page margins, with `12px`–`16px` gaps between cards and `20px`–`24px` between major sections. Bottom navigation is fixed at `68px` height with safe bottom padding on main scroll containers (`pb-24`). Touch targets are at least `44px` × `44px`.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 24px
  page-margin: 16px
```

## Elevation & Depth

Hierarchy relies on tonal contrast between the `#F5F7FA` background and `#FFFFFF` cards, reinforced by subtle, diffused ambient shadows (`0 2px 8px rgba(23, 43, 77, 0.05)`) and `1px` `outline-variant` borders where needed. Avoid heavy drop shadows, neon glows, or frosted-glass `backdrop-blur` overlays.

## Shapes

Modern, friendly rounded corners soften the technical domain: `16px` (`lg`) for primary cards and bottom sheets, `12px` (`md`) for inputs, buttons, and nested step containers, `8px` (`DEFAULT`) for badges and small chips, and `full` (`9999px`) for category pills and floating action buttons.

```yaml
rounded:
  sm: 6px
  DEFAULT: 8px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Transitions are crisp, functional, and understated—never decorative. Interactive taps respond within `100ms`, while bottom sheets and expandable step cards animate smoothly over `200ms`–`240ms`. Avoid continuous looping animations or layout-shifting transitions.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Practical, direct, and reassuring—written in clear, familiar Arabic IT terminology used daily by Help Desk teams (e.g., عنوان IP، الشبكة، الطابعات، كلمات المرور، الملاحظات).
- **Directionality (`RTL`):** Every screen sets `dir="rtl"` and `lang="ar"`. Technical strings (IP addresses, hostnames, Windows paths, service URLs) sit inside `dir="ltr"` spans so punctuation and numbers never invert.
- **Action labels:** Clear Arabic verb phrases (`إضافة مشكلة`، `نسخ IP`، `حفظ الجهاز`، `إضافة خطوة جديدة`).
- **Empty & confirmation states:** Helpful guidance with a direct primary action; destructive actions (deleting a problem, device, password, or note) always trigger a confirmation dialog.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
