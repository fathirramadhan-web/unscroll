# Unscroll

**Unscroll** is a privacy-first, offline Android short-video doomscroll blocker and mindful break companion — redesigned with a **Dark Minimalist / Cyber Calm** aesthetic and powered by **Rust (`unscroll_core` FFI)**, **Flutter / Dart**, and **Kotlin Android AccessibilityService**.

## Features

- **Short-Video Feed Detection**: Counts actual short videos watched (not accidental touches) across Instagram Reels, TikTok, YouTube Shorts, Facebook Reels, and X.
- **Rust FFI Core (`rust/unscroll_core`)**: Fast on-device SHA-256/FNV fingerprinting, sliding-window reel deduplication, mood fatigue evaluation (`Calm`, `Tired`, `Fried`), and intervention rule engine.
- **Mindful Check-ins & Hard Block**: Configurable swipe thresholds for gentle check-in prompts ("Still worth it?") or full-day feed lockouts, plus "Snooze for today".
- **Live Floating Counter Pill**: Draggable `WindowManager` overlay showing today's video count and Cyber Calm mood indicator while scrolling.
- **100% On-Device Privacy**: Everything runs locally on your phone. No accounts, no cloud uploads, no message reading.
- **Bilingual UI**: Full **English** and **Bahasa Indonesia** support.

## Architecture

```
f:\doom
├── rust/unscroll_core/     # Rust FFI crate (hashing, dedup, mood & rule engine)
├── lib/                    # Flutter + Riverpod UI (Cyber Calm dark glass theme)
├── android/app/src/main/   # Kotlin AccessibilityService, ForegroundService, Overlays
├── assets/                 # Custom Unscroll icon, brand SVGs, app badges, Inter fonts
└── docs/                   # Original app analysis & captured screenshots
```
