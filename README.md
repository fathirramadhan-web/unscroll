# Unscroll

**Unscroll** is a privacy-first, offline Android short-video doomscroll blocker and mindful break companion — cloned with 100% feature parity from AntiDoom (`base/base.apk`) and redesigned with a **Dark Minimalist / Cyber Calm** aesthetic, a custom **Unscroll** icon, and a **Rust (`unscroll_core` FFI)** + **Flutter / Dart** + **Kotlin AccessibilityService** architecture.

<p align="left">
  <img src="assets/brand/unscroll-icon.png" width="84" alt="Unscroll Icon" />
</p>

## Features

- **Short-Video Feed Detection**: Counts actual short videos watched across **Instagram Reels**, **TikTok**, **YouTube Shorts**, **Facebook Reels**, and **X** via Android `AccessibilityService`.
- **Rust FFI Core (`rust/unscroll_core`)**: Pure-Rust SHA-256 & FNV-1a video fingerprinting, mood fatigue evaluation (`CALM`, `TIRED`, `FRIED`), check-in / hard-block threshold evaluation, and saved-minutes analytics compiled to `libunscroll_core.so` (`arm64-v8a`, `x86_64`, `armeabi-v7a`).
- **Mindful Check-ins & Hard Block**: Configurable swipe thresholds for gentle check-in prompts ("Still worth it?") or full-day feed lockouts ("Done for today"), plus **Snooze for today** and one-tap **Resume**.
- **Live Floating Counter Pill**: Draggable `WindowManager` overlay showing today's video count and Cyber Calm mood dot while scrolling.
- **100% On-Device Privacy**: No accounts, no cloud uploads, no message reading.
- **Bilingual UI**: Full **English** and **Bahasa Indonesia** localization.

## Screenshots

- **Original App Reference Screenshots**: [`docs/screenshots/original/`](docs/screenshots/original/)
- **Unscroll Cyber Calm Redesign Screenshots**: [`docs/screenshots/unscroll/`](docs/screenshots/unscroll/)

| Screen / Feature | Unscroll Screenshot |
|---|---|
| Onboarding Step 1 (Language) | [01_onboarding_language.png](docs/screenshots/unscroll/01_onboarding_language.png) |
| Onboarding Step 2 (Apps Grid) | [02_onboarding_apps.png](docs/screenshots/unscroll/02_onboarding_apps.png) |
| Onboarding Step 3 (Stop Mode) | [03_onboarding_mode.png](docs/screenshots/unscroll/03_onboarding_mode.png) |
| Onboarding Step 4 (Permissions) | [04_onboarding_permissions.png](docs/screenshots/unscroll/04_onboarding_permissions.png) |
| Accessibility Disclosure Sheet | [05_accessibility_disclosure.png](docs/screenshots/unscroll/05_accessibility_disclosure.png) |
| Dashboard (Ring Gauge & Mood) | [06b_dashboard_active_ring.png](docs/screenshots/unscroll/06b_dashboard_active_ring.png) |
| Dashboard (Stats & Per-App) | [07_dashboard_stats.png](docs/screenshots/unscroll/07_dashboard_stats.png) |
| Settings & Rules | [08_settings_top.png](docs/screenshots/unscroll/08_settings_top.png) |
| Check-in Number Sheet | [09_checkin_sheet.png](docs/screenshots/unscroll/09_checkin_sheet.png) |
| Language Selector Sheet | [11_language_sheet.png](docs/screenshots/unscroll/11_language_sheet.png) |
| Permissions Setup Flow | [12_setup_flow.png](docs/screenshots/unscroll/12_setup_flow.png) |
| Break Screen (Check-in) | [13_break_preview_checkin.png](docs/screenshots/unscroll/13_break_preview_checkin.png) |
| Break Screen (Hard Block) | [14_break_preview_hard_block.png](docs/screenshots/unscroll/14_break_preview_hard_block.png) |
| Support / Thank You Modal | [15_thank_you_dialog.png](docs/screenshots/unscroll/15_thank_you_dialog.png) |

## Architecture

```
f:\doom
├── rust/unscroll_core/     # Rust FFI crate (SHA-256, mood & rule engine)
├── lib/                    # Flutter + Riverpod UI (Cyber Calm dark glass theme)
├── android/app/src/main/   # Kotlin AccessibilityService, ForegroundService, Overlays
├── assets/                 # Custom Unscroll icon, brand SVGs, app badges, Inter fonts
├── test/                   # Flutter unit & widget tests
└── docs/                   # Original app analysis & captured screenshots
```
