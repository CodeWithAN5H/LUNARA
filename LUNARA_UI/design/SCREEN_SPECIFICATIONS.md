# LUNARA Screen Specifications

## Navigation Architecture

Five primary destinations in a mobile-first Android bottom navigation bar:
1. **Home** (`#screen-home`)
2. **Explore** (`#screen-explore`)
3. **Create / Script Studio** (`#screen-create`)
4. **Saved** (`#screen-saved`)
5. **Profile & Settings** (`#screen-profile`)

Secondary immersive destinations:
- **Live Intro** (`#intro-overlay`)
- **Onboarding** (`#onboarding-overlay`)
- **Meditation Player** (`#player-overlay` + `#mini-player`)
- **Visualization** (`#screen-visualization`)
- **Affirmations & Gratitude** (`#screen-affirmations`)
- **Voice Library** (`#screen-voices`)

## Screen Breakdown

- **A. Live Intro:** Animated crescent & aura reveal with non-technical initialization phases (*Preparing your quiet space…*, *Loading local library…*) and immediate skip option.
- **B. Onboarding:** 4 concise slides introducing Meditation, Visualization, Manifestation/Script Studio, and optional Language (EN/HI) + Goal preferences, with Skip always accessible.
- **C. Home:** Time-aware greeting, 5-state mood check-in, Midnight Lake Drift hero card, Quick Breath bottom sheet, Continue Listening progress card, Daily Affirmation, Visualization horizontal strip, Recently Played list, and subtle Rhythm summary.
- **D. Explore:** Live search bar, Featured Collections (Visualization & Affirmations), 10 category chips (Meditation, Mindfulness, Breathing, Stress Relief, Relaxation, Sleep, Visualization, Manifestation, Affirmations, Gratitude), and brief skeleton loading state.
- **E. Meditation Player:** Full-screen atmospheric environment, breathing orb, simulated narration captions, play/pause, `-15s`/`+15s` seek, 3-channel mix (Voice, Ambience, Music), Quiet Mode dimming, Minimize to persistent Mini Player, and native `<dialog>` exit confirmation.
- **F. Visualization:** Dedicated space for Future-Self, Goal, Dream-Life, and Guided Imagery sessions launching directly into the player.
- **G. Affirmations:** Curated & personal affirmations, favourite toggling, and a local Gratitude Practice log.
- **H. Script Studio:** Monospace script editor with one-tap cue insertion (`[PAUSE: 10s]`, `[BREATHE: 4s]`, `[WAIT: 30s]`, `[REPEAT: 3]`, `[SOUND: rain]`, `[SPEED: slow]`), live timeline parser, segment-level bottom-sheet editor, simulated narration preview, and Save to Custom Sessions.
- **I. Voice Library:** Filterable by English/Hindi, showing Android System TTS, downloadable offline packs, and free natural AI voice cards with simulated preview and download state.
- **J. Saved:** Filterable tabs for Meditations, Affirmations, Custom Sessions, Imported Scripts, and Downloaded Packs.
- **K. Profile & Settings:** Local profile summary, EN/HI switcher, Voice Library link, Midnight/Soft Dusk appearance toggle, Gentle Reminders switch, and Privacy info modal.
