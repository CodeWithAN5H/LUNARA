# LUNARA Design System

## 1. Colour Tokens

| Token | Hex / Value | Usage |
|---|---|---|
| `--bg-deep` | `#050914` | Desktop stage backdrop |
| `--bg-primary` | `#080E1C` | Primary app canvas (Midnight Dreamscape) |
| `--bg-secondary` | `#101A2D` | Cards, inputs, bottom sheets |
| `--bg-elevated` | `#17243A` | Elevated surfaces, active cards |
| `--accent-primary` | `#A9BDF5` | Primary actions, active nav, moonlit highlight |
| `--accent-secondary` | `#91B8C5` | Calm nature accents, offline badges |
| `--accent-lavender` | `#B7A8D8` | Visualization & affirmation accents |
| `--accent-warm` | `#E2BE9B` | Dawn warmth & simulated-feature indicator |
| `--text-primary` | `#F1F3FA` | Headings and primary copy |
| `--text-secondary` | `#A3AEC3` | Subtitles, metadata, descriptions |
| `--text-muted` | `#6C7993` | Inactive navigation and secondary labels |

## 2. Typography Scale

- **Display Serif:** `Cormorant Garamond`, Georgia, serif — used for screen titles, wordmark, and daily affirmations.
- **UI Sans:** `Plus Jakarta Sans`, `Noto Sans Devanagari`, system-ui, sans-serif — used for body copy, controls, and Hindi localization.
- **Monospace:** `JetBrains Mono`, ui-monospace, monospace — used for Script Studio cue tags (`[PAUSE: 10s]`, `[BREATHE: 4s]`).

## 3. Spacing, Radius & Elevation

- **Spacing Scale:** `4px`, `8px`, `12px`, `16px`, `20px`, `24px`, `32px`, `40px`.
- **Corner Radii:** `6px` (`xs`), `10px` (`sm` for inputs/mood pills), `16px` (`md` for cards), `22px` (`lg` for hero cards & dialogs), `999px` (`pill` for buttons and filter chips).
- **Elevation:** Soft atmospheric shadows (`0 10px 30px rgba(3, 6, 16, 0.42)`) paired with subtle `1px` hairlines (`rgba(169, 189, 245, 0.11)`). Avoid heavy neon glows or excessive blur.

## 4. Motion Language

- **Easing:** `cubic-bezier(0.22, 1, 0.36, 1)` (`--ease-calm`) for natural deceleration without bounce.
- **Durations:** `180ms` (micro-interactions), `320ms` (screen & sheet transitions), `560ms` (intro & player environment fades).
- **Accessibility:** Ambient animations (starlight drift, breathing orb, intro rings) are gated behind `@media (prefers-reduced-motion: no-preference)`.
