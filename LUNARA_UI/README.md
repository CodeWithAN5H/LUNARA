# LUNARA — Interactive UI/UX Prototype

LUNARA is a meditation, visualization, manifestation, and personal wellness application prototype designed for Android (mobile-first) with desktop preview support.

## Directory Structure

```
LUNARA_UI/
├── index.html                  # Main interactive HTML5 prototype
├── README.md                   # Local run instructions & overview
├── css/
│   ├── style.css               # Design tokens, typography, intro & dialog rules
│   ├── components.css          # Reusable UI components, player & timeline editor
│   └── responsive.css          # Mobile-first shell + desktop preview inspector
├── js/
│   ├── data.js                 # Bilingual (EN / HI) sample content & scripts
│   ├── navigation.js           # Smooth screen & View Transition navigation
│   ├── interactions.js         # Intro, onboarding, player, script parser & dialogs
│   └── app.js                  # State management & DOM rendering
├── assets/
│   ├── logo/                   # Primary SVG logo, symbol, PNGs & variations
│   ├── backgrounds/            # Atmospheric midnight & nature SVG environments
│   ├── illustrations/          # Custom vector illustrations
│   └── screenshots/            # Verified screen captures
└── design/
    ├── DESIGN_SYSTEM.md        # Colour, type, spacing, motion & component tokens
    ├── BRAND_GUIDELINES.md     # Identity, logo usage & voice/tone
    └── SCREEN_SPECIFICATIONS.md# Screen-by-screen architecture & Flutter handoff notes
```

## Running Locally

### Option 1: Direct Browser Open
Open `LUNARA_UI/index.html` directly in Chrome, Edge, or Firefox. All assets are local SVGs and vanilla JS with system font fallbacks.

### Option 2: Local Static Server (Recommended)
From the `LUNARA_UI` folder:

```powershell
python -m http.server 8080
```

Then open `http://localhost:8080` in your browser.

## Prototype Notes

- **Simulated Services:** Voice previews, offline voice pack downloads, and meditation audio playback are clearly labelled as simulated UI interactions for prototyping purposes.
- **Persistence:** User preferences, mood check-in, saved items, custom scripts, and gratitude notes persist locally via `localStorage`.
- **Accessibility:** Uses native `<dialog>` elements for modals and bottom sheets, respects `prefers-reduced-motion`, and supports English and Hindi (`EN` / `HI`) switching.
