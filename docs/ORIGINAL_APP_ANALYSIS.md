# Original App Analysis & Feature Map (`com.antidoom`)

This document captures the full reverse-engineered feature set, screen inventory, native Android service architecture, and visual reference screenshots from the base application (`base/base.apk`) prior to building **Unscroll**.

## 1. Screen & Dialog Inventory

| # | Screen / Modal | Purpose | Reference Screenshot |
|---|---|---|---|
| 0 | Splash Screen | Minimalist brand launch screen | [00_splash_screen.png](screenshots/original/00_splash_screen.png) |
| 1 | Onboarding Step 1 (Language) | Choose English or Bahasa Indonesia | [01_onboarding_language.png](screenshots/original/01_onboarding_language.png) |
| 2 | Onboarding Step 2 (Apps) | Select short-video platforms (Instagram, TikTok, YouTube, X, Facebook) | [02_onboarding_apps.png](screenshots/original/02_onboarding_apps.png) |
| 3 | Onboarding Step 3 (Stop Mode) | Choose Check-in reminders vs Hard block + swipe threshold | [03_onboarding_mode.png](screenshots/original/03_onboarding_mode.png) |
| 4 | Onboarding Step 4 (Permissions) | Accessibility Service + Battery/Autostart keep-alive setup | [04_onboarding_permissions.png](screenshots/original/04_onboarding_permissions.png) |
| 5 | Accessibility Disclosure Sheet | Prominent privacy disclosure before opening Android Accessibility settings | [05_accessibility_disclosure.png](screenshots/original/05_accessibility_disclosure.png) |
| 6 | Supporter / Thank You Gate | Optional support & remove-ads prompt | [06_thank_you_dialog.png](screenshots/original/06_thank_you_dialog.png) |
| 7 | Dashboard (Top & Stats) | Progress gauge, next check-in target, setup banner, protection switch, Today/Breaks/Saved summary, per-app counts | [07_dashboard_top.png](screenshots/original/07_dashboard_top.png) & [08_dashboard_mid.png](screenshots/original/08_dashboard_mid.png) |
| 8 | Settings / Blocklist | Rules (`Check-ins`, `Check in every`, `Hard block`), `Apps to watch`, `General` (`Floating counter`, `Language`, `Permissions`, `Preview break screen`), Support, About | [09_settings_top.png](screenshots/original/09_settings_top.png), [12_settings_apps_and_prefs.png](screenshots/original/12_settings_apps_and_prefs.png), [11_settings_bottom.png](screenshots/original/11_settings_bottom.png) |
| 9 | Check-in & Hard Block Sheets | Numeric bottom sheets to configure swipe thresholds | [13_checkin_sheet.png](screenshots/original/13_checkin_sheet.png) & [18_hard_block_sheet.png](screenshots/original/18_hard_block_sheet.png) |
| 10 | Language Selector Sheet | Switch EN / ID dynamically | [15_language_sheet.png](screenshots/original/15_language_sheet.png) |
| 11 | Permissions Setup Flow | Checklist of Accessibility + Background keep-alive steps | [16_setup_flow.png](screenshots/original/16_setup_flow.png) |
| 12 | Break Screen Preview | Interactive preview of the dark frosted break screen ("Still worth it?", Stop here / Keep going / Snooze for today) | [17_break_preview.png](screenshots/original/17_break_preview.png) |
| 13 | Licenses | Open-source license browser | [19_licenses.png](screenshots/original/19_licenses.png) |

## 2. Core Technical Features

- **Android Accessibility Service**: Monitors `typeWindowStateChanged`, `typeWindowContentChanged`, `typeViewScrolled`, and `typeWindowsChanged` specifically for watched short-video packages (`com.instagram.android`, `com.zhiliaoapp.musically`, `com.ss.android.ugc.trill`, `com.google.android.youtube` + variants, `com.facebook.katana`, `com.twitter.android`).
- **On-Device Privacy & Deduplication**: Extracts active short-video metadata (creator/caption) locally, hashes it (`SHA-256`) in a sliding ring buffer so revisiting the same reel does not double-count, and never transmits text or messages.
- **Floating Pill Counter (`WindowManager`)**: Draggable top-center overlay displaying live daily count and mood state (`CALM`, `TIRED`, `FRIED`).
- **Break & Hard-Block Interceptor**: Launches break check-in overlay every `N` swipes or hard-locks short-video feeds for the rest of the day at `force_block_at`, with daily midnight reset and `Snooze for today` override.
- **Foreground Keep-Alive & Boot Receiver**: Foreground notification service + `BOOT_COMPLETED` / `MY_PACKAGE_REPLACED` receiver + OEM autostart/battery shortcuts.

## 3. Unscroll Redesign Plan (Dark Minimalist / Cyber Calm)

- **Brand & Icon**: Renamed to **Unscroll** with a custom cyber-calm lens + pause emblem (`#090B10` dark obsidian base, emerald `#10B981` to violet `#8B5CF6` gradient accents).
- **UI Redesign**: Complete dark glassmorphic surface hierarchy (`#090B10` canvas, `#121722` translucent glass cards, subtle 1px borders, glow ring gauge, unified mood pill, refined dark cards & sheets).
- **Rust Core Engine (`rust/unscroll_core`)**: FFI-linked Rust crate handling SHA-256/FNV video fingerprinting, sliding-window deduplication, mood calculation, break/block state evaluation, and time-saved analytics.
