<div align="center">
  <img src="assets/brand/unscroll-icon.png" width="68" height="68" alt="Unscroll App Icon" />
  <h1>Unscroll</h1>
  <p><strong>Doomscroll Blocker &amp; Mindful Break Companion</strong></p>
  <p>Rust FFI Core &middot; Flutter &amp; Riverpod &middot; Kotlin Android AccessibilityService</p>
</div>

---

## Project Overview

**Unscroll** is a **100% offline, privacy-first** Android application designed to help users break unconscious *doomscrolling* habits across short-video platforms (**Instagram Reels**, **TikTok**, **YouTube Shorts**, **Facebook Reels**, and **X**).

Unlike conventional app timers that lock entire applications (blocking essential chats or searches), Unscroll specifically detects **when you are inside a short-video feed**, counts actual videos watched (not accidental screen taps), tracks focus fatigue via a **Mood Engine**, and delivers mindful check-in prompts (**Check-in**) or daily feed lockouts (**Hard Block**).

The app features a **Dark Minimalist / Cyber Calm** aesthetic (deep obsidian surfaces, *frosted glass* cards, and subtle emerald-to-violet accents) paired with a custom icon and visual identity.

---

## Key Features

- **Targeted Short-Video Feed Detection**: Recognizes short-video feeds in Instagram Reels, TikTok, YouTube Shorts (including alternate clients such as ReVanced/RVX), Facebook Reels, and X.
- **On-Device Video Deduplication (SHA-256)**: Generates short content hashes from visible feed metadata combined with a *sliding ring buffer* so rewatching the same video does not double-count—without ever storing raw text or reading private messages.
- **Rust FFI Core (`unscroll_core`)**: Native Rust engine compiled to `libunscroll_core.so` (`arm64-v8a`, `x86_64`, `armeabi-v7a`) handling SHA-256/FNV-1a hashing, mood evaluation (`CALM`, `TIRED`, `FRIED`), progress calculation, and estimated time saved.
- **Two Intervention Modes**:
  - **Check-in (`Still worth it?`)**: Appears every *N* swipes, letting you choose *Stop here*, *Keep going*, or *Snooze for today*.
  - **Hard Block (`Done for today`)**: Locks short-video feeds for the rest of the day (auto-resetting at midnight) once your daily threshold is reached.
- **Floating Counter Pill**: Draggable on-screen pill overlay showing live swipe counts and a real-time mood indicator dot while scrolling.
- **Built-in Simulation & Live Preview**: `+10 test swipes` trigger on the Dashboard and `Preview break screen` in Settings to test break flows without opening external social apps.
- **Bilingual Support (EN / ID)**: Full English and Bahasa Indonesia localization switchable at any time.

---

## Application Flow

```
┌─────────────────────────────────────────────────────────────────────────────┐
│ 1. ONBOARDING (4 Steps)                                                     │
│    Choose Language (EN/ID) ─▶ Select Target Apps ─▶ Pick Stop Mode          │
│    (Check-in / Hard Block + Swipe Limit) ─▶ Disclosure & System Permissions │
└──────────────────────────────────────┬──────────────────────────────────────┘
                                       ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ 2. BACKGROUND MONITORING (Android Native)                                   │
│    UnscrollAccessibilityService listens to window/scroll events strictly    │
│    for blocklisted apps. UnscrollForegroundService keeps monitoring alive,  │
│    and RestartReceiver restores the service after device reboot.            │
└──────────────────────────────────────┬──────────────────────────────────────┘
                                       ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ 3. FEED DETECTION & DEDUPLICATION                                           │
│    AppDetector verifies short-video UI nodes, derives a short SHA-256       │
│    fingerprint, and checks the 40-item ring buffer.                         │
│    If new ─▶ record count in NativePrefs & update Floating Counter Pill.    │
└──────────────────────────────────────┬──────────────────────────────────────┘
                                       ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ 4. RULE & MOOD EVALUATION (Rust FFI Core + OverlayManager)                  │
│    • RustEngine computes mood (CALM / TIRED / FRIED) & intervention state.  │
│    • When Check-in or Hard Block triggers (and not Snoozed) ─▶              │
│      OverlayManager renders a full-screen break overlay above the feed.     │
└──────────────────────────────────────┬──────────────────────────────────────┘
                                       ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ 5. DASHBOARD & SETTINGS (Flutter + Riverpod)                                │
│    Two-way sync via MethodChannel ("com.unscroll/native") to display the    │
│    daily progress ring, Today/Breaks/Saved metrics, and rule controls.      │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## System Architecture

| Layer | Technology | Responsibility |
|---|---|---|
| **Presentation & State** | Flutter 3.50, Dart 3.14, `flutter_riverpod` | Cyber Calm UI (Onboarding, Dashboard, Settings, Break Preview, Sheets), reactive state management (`AppStateNotifier`), and EN/ID localization. |
| **FFI Compute Core** | Rust (`rust/unscroll_core`), `dart:ffi` | Pure-Rust SHA-256 & FNV-1a hashing, mood evaluation (`CALM`/`TIRED`/`FRIED`), *saved minutes* calculator, and intervention action engine (`None`/`CheckIn`/`HardBlock`). |
| **Native Bridge** | Flutter `MethodChannel` (`com.unscroll/native`) | Synchronizes rules (`warnEnabled`, `warnEvery`, `forceBlockAt`, `blocklist`, `language`), foreground service control, permission status, and live swipe event streams. |
| **Android Native Services** | Kotlin (`AccessibilityService`, `ForegroundService`, `WindowManager`) | Real-time feed detection, draggable floating counter pill (`TYPE_ACCESSIBILITY_OVERLAY`), full-screen check-in/block overlay, boot restore, and OEM autostart shortcuts. |
| **Local Persistence** | `SharedPreferences` (`unscroll_native` & Flutter prefs) | 100% local storage for daily totals, per-app counts, snooze state, and automatic midnight rollover. |

---

## UI Design: Dark Minimalist / Cyber Calm

| Token | Hex Value | Usage |
|---|---|---|
| `background` | `#090B10` | Deep obsidian canvas with subtle *radial glow* accents |
| `surfaceGlass` | `#CC131926` | Translucent frosted glass cards (*backdrop blur* + `#232D40` border) |
| `emerald` / `emeraldGlow` | `#10B981` / `#34D399` | Active protection state, `CALM` mood, and primary highlights |
| `violet` / `violetGlow` | `#8B5CF6` / `#A78BFA` | CTA gradients, *Breaks* metrics, and *Snooze* banner |
| `amber` | `#F59E0B` | Setup permission reminders and `TIRED` mood |
| `coral` | `#F43F5E` | *Hard Block* mode and `FRIED` mood |

Typography pairs **Inter** for body/UI labels with **InterTight** using *tabular figures* so swipe counters remain steady as numbers increment.

---

## Screenshot Gallery

### Unscroll UI Showcase

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/01_onboarding_language.png" alt="Onboarding Language" /><br/>
      <sub><b>Onboarding 1:</b> Language Selection</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/02_onboarding_apps.png" alt="Onboarding Apps" /><br/>
      <sub><b>Onboarding 2:</b> Target Apps</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/03_onboarding_mode.png" alt="Onboarding Mode" /><br/>
      <sub><b>Onboarding 3:</b> Stop Mode &amp; Limit</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/05_accessibility_disclosure.png" alt="Accessibility Disclosure" /><br/>
      <sub><b>Disclosure:</b> Privacy Transparency</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/06b_dashboard_active_ring.png" alt="Dashboard Ring Gauge" /><br/>
      <sub><b>Dashboard:</b> Ring Gauge &amp; Mood</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/07_dashboard_stats.png" alt="Dashboard Stats" /><br/>
      <sub><b>Stats:</b> Per-App Breakdown</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/08_settings_top.png" alt="Settings Top" /><br/>
      <sub><b>Settings:</b> Rules &amp; Blocklist</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/13_break_preview_checkin.png" alt="Break Check-in" /><br/>
      <sub><b>Break Screen:</b> Check-in Mode</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/14_break_preview_hard_block.png" alt="Break Hard Block" /><br/>
      <sub><b>Break Screen:</b> Hard Block Mode</sub>
    </td>
  </tr>
</table>

<details>
<summary>View full list of all screenshots (Unscroll &amp; Original Reference)</summary>

- **Unscroll Screenshots**: [`docs/screenshots/unscroll/`](docs/screenshots/unscroll/)
  - [01_onboarding_language.png](docs/screenshots/unscroll/01_onboarding_language.png) &middot; [02_onboarding_apps.png](docs/screenshots/unscroll/02_onboarding_apps.png) &middot; [03_onboarding_mode.png](docs/screenshots/unscroll/03_onboarding_mode.png) &middot; [04_onboarding_permissions.png](docs/screenshots/unscroll/04_onboarding_permissions.png)
  - [05_accessibility_disclosure.png](docs/screenshots/unscroll/05_accessibility_disclosure.png) &middot; [06_dashboard_initial.png](docs/screenshots/unscroll/06_dashboard_initial.png) &middot; [06b_dashboard_active_ring.png](docs/screenshots/unscroll/06b_dashboard_active_ring.png) &middot; [07_dashboard_stats.png](docs/screenshots/unscroll/07_dashboard_stats.png)
  - [08_settings_top.png](docs/screenshots/unscroll/08_settings_top.png) &middot; [09_checkin_sheet.png](docs/screenshots/unscroll/09_checkin_sheet.png) &middot; [10_settings_mid.png](docs/screenshots/unscroll/10_settings_mid.png) &middot; [11_language_sheet.png](docs/screenshots/unscroll/11_language_sheet.png)
  - [12_setup_flow.png](docs/screenshots/unscroll/12_setup_flow.png) &middot; [13_break_preview_checkin.png](docs/screenshots/unscroll/13_break_preview_checkin.png) &middot; [14_break_preview_hard_block.png](docs/screenshots/unscroll/14_break_preview_hard_block.png) &middot; [15_thank_you_dialog.png](docs/screenshots/unscroll/15_thank_you_dialog.png) &middot; [16_settings_bottom.png](docs/screenshots/unscroll/16_settings_bottom.png)
- **Original App Reference & Analysis**: [`docs/ORIGINAL_APP_ANALYSIS.md`](docs/ORIGINAL_APP_ANALYSIS.md) &middot; [`docs/screenshots/original/`](docs/screenshots/original/)

</details>

---

## Directory Structure

```
unscroll/
├── rust/
│   ├── build_android.ps1               # Compiles Rust FFI libs into Android jniLibs
│   └── unscroll_core/
│       ├── Cargo.toml
│       └── src/lib.rs                  # FFI engine (SHA-256, mood, rules, unit tests)
├── lib/
│   ├── main.dart                       # App entry point, dark theme, and root gate
│   ├── core/
│   │   ├── constants/social_apps.dart  # Supported short-video platforms & package IDs
│   │   ├── localization/               # EN & ID strings + LocaleNotifier
│   │   └── theme/                      # AppPalette & AppTheme
│   ├── data/
│   │   ├── models/                     # AppRule & ScrollStat
│   │   └── repositories/               # AppRepository (SharedPreferences)
│   ├── services/
│   │   ├── rust_engine.dart            # Dart FFI bindings + test fallback
│   │   └── native_bridge.dart          # MethodChannel ("com.unscroll/native")
│   └── presentation/
│       ├── providers/                  # AppStateNotifier (Riverpod)
│       ├── onboarding/                 # OnboardingScreen & SetupFlowScreen
│       ├── dashboard/                  # DashboardScreen & CyberRingPainter
│       ├── settings/                   # BlocklistScreen & NumberSheet
│       ├── overlay_preview/            # OverlayPreviewDialog
│       └── widgets/                    # GlassWidgets, Brand, Disclosure, Sheets
├── android/app/src/main/
│   ├── AndroidManifest.xml             # Permissions & Accessibility/ForegroundService declarations
│   ├── jniLibs/                        # Compiled libunscroll_core.so (arm64-v8a, x86_64, armeabi-v7a)
│   ├── res/                            # Adaptive launcher icons, strings, accessibility config
│   └── kotlin/com/unscroll/unscroll/   # AccessibilityService, AppDetector, OverlayManager, Bridge
├── assets/
│   ├── brand/                          # Unscroll icon & SVG brand marks
│   ├── fonts/                          # Inter & InterTight (OFL)
│   └── images/apps/                    # Target social platform icons
├── test/widget_test.dart               # Flutter unit & widget tests
└── docs/                               # Original app analysis & screenshots
```

---

## Build & Testing

1. **Run Rust Unit Tests & Compile Android Native Libraries (optional, prebuilt in `jniLibs/`)**:
   ```powershell
   cd rust/unscroll_core
   cargo test
   # Or build all Android ABI targets via NDK:
   powershell -ExecutionPolicy Bypass -File rust/build_android.ps1
   ```

2. **Run Flutter Tests**:
   ```powershell
   flutter pub get
   flutter test
   ```

3. **Build Release APK**:
   ```powershell
   flutter build apk --release
   ```
   The compiled APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`.
