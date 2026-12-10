---
name: Universal Dev
description: Native app-builder toolchain - indigo workbench surfaces extracted from desktop, extension and sample UIs.
colors:
  primary: "#4f46e5"
  primary-light: "#6366f1"
  brand-violet: "#7c3aed"
  brand-magenta: "#c026d3"
  accent-mint: "#34d399"
  orb-cyan: "#22d3ee"
  orb-amber: "#f59e0b"
  orb-pink: "#ec4899"
  bg: "#ffffff"
  bg-alt: "#f5f6fa"
  fg: "#16181d"
  muted: "#5b6472"
  border: "#e3e6ee"
  bg-dark: "#12141a"
  bg-alt-dark: "#1a1d25"
  fg-dark: "#eceef4"
  muted-dark: "#9aa3b2"
  border-dark: "#2a2f3a"
  ok: "#10b981"
typography:
  display:
    fontFamily: "system-ui, -apple-system, 'Segoe UI', 'Noto Sans Bengali', Roboto, sans-serif"
    fontSize: "20px"
    fontWeight: 700
    letterSpacing: "-0.02em"
  title:
    fontFamily: "system-ui, -apple-system, 'Segoe UI', 'Noto Sans Bengali', Roboto, sans-serif"
    fontSize: "13.5px"
    fontWeight: 700
  body:
    fontFamily: "system-ui, -apple-system, 'Segoe UI', 'Noto Sans Bengali', Roboto, sans-serif"
    fontSize: "13px"
    lineHeight: 1.5
  meta:
    fontFamily: "system-ui, -apple-system, 'Segoe UI', 'Noto Sans Bengali', Roboto, sans-serif"
    fontSize: "12px"
    lineHeight: 1.45
  label:
    fontFamily: "system-ui, -apple-system, 'Segoe UI', 'Noto Sans Bengali', Roboto, sans-serif"
    fontSize: "11px"
    fontWeight: 600
rounded:
  sm: "6px"
  md: "9px"
  lg: "12px"
  card: "14px"
  pill: "999px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "24px"
components:
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.bg}"
    rounded: "{rounded.md}"
    padding: "9px 12px"
  button-primary-hover:
    backgroundColor: "{colors.primary-light}"
    textColor: "{colors.bg}"
    rounded: "{rounded.md}"
    padding: "9px 12px"
  button-ghost:
    backgroundColor: "{colors.bg}"
    textColor: "{colors.fg}"
    rounded: "{rounded.md}"
    padding: "7px 14px"
  card:
    backgroundColor: "{colors.bg-alt}"
    rounded: "{rounded.card}"
    padding: "16px"
  badge:
    backgroundColor: "{colors.ok}"
    rounded: "{rounded.pill}"
    padding: "3px 10px"
---

# Design System: Universal Dev

## Overview

**Creative North Star: "The Indigo Workbench"**

Universal Dev's surfaces are small, dense, professional tools: a Tauri desktop
shell, a browser-extension popup, and generated banners. The aesthetic is a
calm indigo workbench — white and near-black surfaces, one confident indigo
accent, hairline borders instead of shadows, and the gradient `<U/>` mark as
the single brand gesture.

The system preferring restraint is deliberate: these are Operate surfaces where
crews scan and act. Color appears in the brand mark, the banner mesh, and
state (success green), never as decoration across the tool chrome.

**Key Characteristics:**

- One indigo primary, used sparingly; everything else is neutral
- System font stack with Bengali shaping support; no webfonts
- Flat by default: hairline borders and tonal layering, no drop shadows in UI chrome
- Dark mode follows the OS (`prefers-color-scheme`), same tokens, flipped values
- The gradient squircle mark is the only expressive element

## Colors

A restrained indigo system: one accent, warm-gray neutrals, and a vivid brand
gradient reserved for the mark and marketing banners.

### Primary

- **Indigo Primary** (#4f46e5): Actions, links, focus-visible affordances, the mark's gradient start. The one voice of the system.
- **Indigo Light** (#6366f1): Dark-mode primary and hover lift of the primary button.

### Secondary

- **Brand Violet** (#7c3aed): Gradient midpoint — mark and banner mesh only.
- **Brand Magenta** (#c026d3): Gradient end — banner mesh only, never UI chrome.

### Tertiary

- **Accent Mint** (#34d399): The "build succeeded" dot on the mark. Used nowhere else.
- **Orb Cyan / Amber / Pink** (#22d3ee / #f59e0b / #ec4899): Banner glow orbs only.

### Neutral

- **Paper** (#ffffff): Light surface.
- **Mist** (#f5f6fa): Raised surface, header/footer bands, cards.
- **Ink** (#16181d): Primary text.
- **Slate Muted** (#5b6472): Secondary text, labels.
- **Hairline** (#e3e6ee): Borders and dividers.
- **Night** (#12141a), **Night Raised** (#1a1d25), **Night Ink** (#eceef4), **Night Muted** (#9aa3b2), **Night Hairline** (#2a2f3a): The dark-scheme counterparts, selected by `prefers-color-scheme`.
- **Success** (#10b981): Status badges only.

### Named Rules

**The One Voice Rule.** Indigo is the only saturated color in product UI. If a screen needs a second accent, it is wrong — fix the hierarchy instead.

**The Gradient Stays in the Mark Rule.** The violet→magenta gradient and glow orbs belong to the logo and banners. Product chrome stays flat neutral + indigo.

## Typography

**Display Font:** system-ui stack (system-ui, -apple-system, "Segoe UI", "Noto Sans Bengali", Roboto, sans-serif)
**Body Font:** system-ui stack (same)
**Label/Mono Font:** system-ui stack; tabular figures by default

**Character:** Native-feeling and unopinionated. The stack exists so Bengali conjuncts and vowel signs shape correctly (the desktop shell includes "Noto Sans Bengali"); there are no webfonts to load.

### Hierarchy

- **Display** (700, 20px, -0.02em): Desktop shell title only. Tight tracking.
- **Title** (700, 13.5–14px): Popup and panel headers.
- **Body** (400, 13px, 1.5): Default text. Keep lines short; these are dense tool surfaces.
- **Meta** (400, 12px, 1.45): Dense data values in label/value grids and compact controls.
- **Label** (600, 11–11.5px): Buttons, meta rows, footers.

### Named Rules

**The No Webfont Rule.** Never add a webfont. The system stack is the design system.

## Layout

Compact tool density: 12px popup padding, 16px card padding, 24px page inset on
the desktop shell. Grids are simple two-column label/value rows and single-column
stacks; there is one breakpoint behavior — the OS dark-mode media query — and no
custom breakpoints. Containers are capped (desktop content ~560px) so lines stay short.

## Elevation & Depth

Flat by default. Depth is tonal: mist/raised surfaces over paper, hairline
borders, and (in banners only) translucent glass panels with a white stroke.
No drop shadows anywhere in product UI.

**The Flat-By-Default Rule.** Surfaces are flat at rest. If a screen feels flat, add hierarchy (spacing, weight, hairline), not shadow.

_Banners are the exception: the glass panel (white 10% fill, 30% stroke) and the 3D-extruded mark live in marketing assets only._

## Shapes

Gently curved everywhere: 9px buttons and inputs, 12–14px cards, 12px logo tile,
full pills for badges. The logo's squircle (224px radius at 1024) sets the brand
corner language; UI radii are its scaled-down relatives.

## Components

Compact, tactile, restrained. One primary button per surface.

### Buttons

- **Shape:** gently curved (9px radius)
- **Primary:** indigo fill, white text, 8×10px padding; hover lifts to indigo-light
- **Ghost:** paper fill, ink text, hairline border; hover tints border/text indigo

### Cards / Containers

- **Corner Style:** gently curved (12–14px)
- **Background:** mist (`{colors.bg-alt}`)
- **Shadow Strategy:** none — tonal layering only (see Elevation)
- **Border:** hairline (1px)
- **Internal Padding:** 16px

### Chips (badges)

- **Style:** pill (999px), success-green tinted background, 11px bold text
- **State:** status only; never interactive

### Navigation

- **Style:** header band in mist with hairline bottom border; 22–32px mark; title + muted subtitle. Footer bands mirror the header.

## Do's and Don'ts

### Do:

- **Do** use indigo as the single accent; reach for neutrals first.
- **Do** keep the system font stack; include "Noto Sans Bengali" wherever Bengali text can render.
- **Do** follow `prefers-color-scheme` with the paired dark tokens.
- **Do** keep the `<U/>` mark and gradient confined to the logo and banners.

### Don't:

- **Don't** add a second saturated UI color, a webfont, or a drop shadow to product chrome.
- **Don't** nest cards inside cards or put gray text on colored backgrounds.
- **Don't** use the banner mesh/orbs/glass inside app UI.
- **Don't** remove or alter the developer credit in any surface (see NOTICE).
