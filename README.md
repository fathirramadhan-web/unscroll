<div align="center">
  <img src="assets/brand/unscroll-icon.png" width="68" height="68" alt="Unscroll App Icon" />
  <h1>Unscroll</h1>
  <p><strong>Cyber Calm Short-Video Doomscroll Blocker &amp; Mindful Break Companion</strong></p>
  <p>Rust FFI Core &middot; Flutter &amp; Riverpod &middot; Kotlin Android AccessibilityService</p>
</div>

---

## Ringkasan Proyek

**Unscroll** adalah aplikasi Android *privacy-first* yang berjalan **100% offline** untuk membantu pengguna menghentikan kebiasaan *doomscrolling* tanpa sadar pada platform video pendek (**Instagram Reels**, **TikTok**, **YouTube Shorts**, **Facebook Reels**, dan **X**).

Berbeda dengan pengatur batas waktu aplikasi biasa yang memblokir keseluruhan aplikasi (sehingga mengganggu chat atau pencarian penting), Unscroll mendeteksi secara spesifik **ketika pengguna berada di feed video pendek**, menghitung jumlah video yang ditonton (bukan sekadar sentuhan layar), memantau tingkat kelelahan fokus (*Mood Engine*), serta menghadirkan jeda sadar (*Check-in*) atau penguncian feed harian (*Hard Block*).

Aplikasi ini dirancang ulang dengan estetika **Dark Minimalist / Cyber Calm** (obsidian gelap, efek *frosted glass*, dan aksen gradasi emerald–violet) serta dilengkapi icon dan identitas visual khusus.

---

## Fitur Utama

- **Deteksi Feed Video Pendek Spesifik**: Mengenali feed video pendek di Instagram Reels, TikTok, YouTube Shorts (termasuk varian klien seperti ReVanced/RVX), Facebook Reels, dan X.
- **Deduplikasi Video On-Device (SHA-256)**: Menggunakan hash pendek berbasis konten layar dan *sliding ring buffer* agar menonton ulang video yang sama tidak terhitung ganda—tanpa pernah menyimpan teks atau membaca pesan pribadi.
- **Rust FFI Core (`unscroll_core`)**: Engine inti berbahasa Rust yang dikompilasi ke `libunscroll_core.so` (`arm64-v8a`, `x86_64`, `armeabi-v7a`) untuk kalkulasi hash SHA-256/FNV-1a, evaluasi mood (`CALM`, `TIRED`, `FRIED`), progres target, dan estimasi waktu yang berhasil dihemat.
- **Dua Mode Penghentian**:
  - **Check-in (`Still worth it?`)**: Muncul setiap kelipatan *N* swipe agar pengguna memilih *Stop here*, *Keep going*, atau *Snooze for today*.
  - **Hard Block (`Done for today`)**: Mengunci feed video pendek hingga pergantian hari (reset otomatis tengah malam) setelah mencapai batas harian.
- **Floating Counter Pill**: Overlay kapsul melayang di atas layar yang dapat digeser (*draggable*) dengan titik indikator mood secara *real-time*.
- **Simulasi Uji & Preview Langsung**: Tombol `+10 test swipes` di Dashboard dan `Preview break screen` di Pengaturan untuk menguji alur intervensi langsung tanpa harus membuka aplikasi sosial media.
- **Bilingual (EN / ID)**: Dukungan penuh Bahasa Inggris dan Bahasa Indonesia yang dapat diubah kapan saja.

---

## Alur Kerja Aplikasi (*Application Flow*)

```
┌─────────────────────────────────────────────────────────────────────────────┐
│ 1. ONBOARDING (4 Langkah)                                                   │
│    Pilih Bahasa (EN/ID) ─▶ Pilih Aplikasi Target ─▶ Pilih Mode (Check-in /  │
│    Hard Block + Batas Swipe) ─▶ Disclosure & Izin Sistem                    │
└──────────────────────────────────────┬──────────────────────────────────────┘
                                       ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ 2. PEMANTAUAN LATAR BELAKANG (Android Native)                               │
│    UnscrollAccessibilityService mendengarkan event window/scroll hanya pada │
│    aplikasi di blocklist. UnscrollForegroundService menjaga proses tetap     │
│    hidup dan RestartReceiver memulihkan layanan setelah reboot.             │
└──────────────────────────────────────┬──────────────────────────────────────┘
                                       ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ 3. DETEKSI FEED & DEDUPLIKASI                                               │
│    AppDetector memverifikasi node UI feed video pendek, membentuk sidik jari│
│    SHA-256 pendek, lalu memeriksa ring buffer (40 video terakhir).          │
│    Jika video baru ─▶ catat hitungan ke NativePrefs & perbarui Floating Pill│
└──────────────────────────────────────┬──────────────────────────────────────┘
                                       ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ 4. EVALUASI ATURAN & MOOD (Rust FFI Core + OverlayManager)                  │
│    • RustEngine mengevaluasi mood (CALM / TIRED / FRIED) & batas intervensi │
│    • Jika mencapai Check-in atau Hard Block (dan tidak sedang Snooze) ─▶    │
│      OverlayManager menampilkan layar jeda penuh di atas aplikasi video.    │
└──────────────────────────────────────┬──────────────────────────────────────┘
                                       ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ 5. DASHBOARD & PENGATURAN (Flutter + Riverpod)                              │
│    Sinkronisasi dua arah via MethodChannel ("com.unscroll/native") untuk    │
│    menampilkan gauge harian, metrik Today/Breaks/Saved, dan ubah aturan.    │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Arsitektur Sistem

| Layer | Teknologi | Tanggung Jawab |
|---|---|---|
| **Presentation & State** | Flutter 3.50, Dart 3.14, `flutter_riverpod` | UI *Cyber Calm* (Onboarding, Dashboard, Settings, Break Preview, Sheets), manajemen state reaktif (`AppStateNotifier`), dan lokalisasi EN/ID. |
| **FFI Compute Core** | Rust (`rust/unscroll_core`), `dart:ffi` | Pure-Rust SHA-256 & FNV-1a hashing, mesin evaluasi mood (`CALM`/`TIRED`/`FRIED`), kalkulator *saved minutes*, dan penentu aksi intervensi (`None`/`CheckIn`/`HardBlock`). |
| **Native Bridge** | Flutter `MethodChannel` (`com.unscroll/native`) | Sinkronisasi aturan (`warnEnabled`, `warnEvery`, `forceBlockAt`, `blocklist`, `language`), kontrol layanan foreground, status izin, serta streaming event swipe ke UI. |
| **Android Native Services** | Kotlin (`AccessibilityService`, `ForegroundService`, `WindowManager`) | Deteksi feed real-time, overlay kapsul melayang (`TYPE_ACCESSIBILITY_OVERLAY`), layar blokir/istirahat penuh, auto-restart saat boot, dan shortcut pengaturan OEM. |
| **Local Persistence** | `SharedPreferences` (`unscroll_native` & Flutter prefs) | Penyimpanan 100% lokal untuk statistik harian, hitungan per aplikasi, status snooze, dan reset otomatis saat pergantian tanggal. |

---

## Desain UI: Dark Minimalist / Cyber Calm

| Token | Nilai Hex | Penggunaan |
|---|---|---|
| `background` | `#090B10` | Kanvas obsidian utama dengan *radial glow* halus |
| `surfaceGlass` | `#CC131926` | Kartu kaca transparan (*backdrop blur* + border `#232D40`) |
| `emerald` / `emeraldGlow` | `#10B981` / `#34D399` | Status aktif, mood `CALM`, dan aksen utama |
| `violet` / `violetGlow` | `#8B5CF6` / `#A78BFA` | Gradasi CTA, statistik jeda (*Breaks*), dan status *Snooze* |
| `amber` | `#F59E0B` | Peringatan setup izin dan mood `TIRED` |
| `coral` | `#F43F5E` | Mode *Hard Block* dan mood `FRIED` |

Tipografi menggunakan **Inter** (teks UI) dan **InterTight** dengan *tabular figures* untuk angka counter agar tidak bergeser saat bertambah.

---

## Galeri Screenshot

### Tampilan Unscroll (Cyber Calm Redesign)

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/01_onboarding_language.png" alt="Onboarding Language" /><br/>
      <sub><b>Onboarding 1:</b> Pilih Bahasa</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/02_onboarding_apps.png" alt="Onboarding Apps" /><br/>
      <sub><b>Onboarding 2:</b> Aplikasi Target</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/03_onboarding_mode.png" alt="Onboarding Mode" /><br/>
      <sub><b>Onboarding 3:</b> Mode &amp; Batas</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/05_accessibility_disclosure.png" alt="Accessibility Disclosure" /><br/>
      <sub><b>Disclosure:</b> Transparansi Privasi</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/06b_dashboard_active_ring.png" alt="Dashboard Ring Gauge" /><br/>
      <sub><b>Dashboard:</b> Ring Gauge &amp; Mood</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/07_dashboard_stats.png" alt="Dashboard Stats" /><br/>
      <sub><b>Statistik:</b> Per-App Breakdown</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/08_settings_top.png" alt="Settings Top" /><br/>
      <sub><b>Settings:</b> Aturan &amp; Blocklist</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/13_break_preview_checkin.png" alt="Break Check-in" /><br/>
      <sub><b>Break Screen:</b> Mode Check-in</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/unscroll/14_break_preview_hard_block.png" alt="Break Hard Block" /><br/>
      <sub><b>Break Screen:</b> Mode Hard Block</sub>
    </td>
  </tr>
</table>

<details>
<summary>Lihat daftar lengkap seluruh screenshot (Unscroll &amp; Referensi Asli)</summary>

- **Unscroll Screenshots**: [`docs/screenshots/unscroll/`](docs/screenshots/unscroll/)
  - [01_onboarding_language.png](docs/screenshots/unscroll/01_onboarding_language.png) &middot; [02_onboarding_apps.png](docs/screenshots/unscroll/02_onboarding_apps.png) &middot; [03_onboarding_mode.png](docs/screenshots/unscroll/03_onboarding_mode.png) &middot; [04_onboarding_permissions.png](docs/screenshots/unscroll/04_onboarding_permissions.png)
  - [05_accessibility_disclosure.png](docs/screenshots/unscroll/05_accessibility_disclosure.png) &middot; [06_dashboard_initial.png](docs/screenshots/unscroll/06_dashboard_initial.png) &middot; [06b_dashboard_active_ring.png](docs/screenshots/unscroll/06b_dashboard_active_ring.png) &middot; [07_dashboard_stats.png](docs/screenshots/unscroll/07_dashboard_stats.png)
  - [08_settings_top.png](docs/screenshots/unscroll/08_settings_top.png) &middot; [09_checkin_sheet.png](docs/screenshots/unscroll/09_checkin_sheet.png) &middot; [10_settings_mid.png](docs/screenshots/unscroll/10_settings_mid.png) &middot; [11_language_sheet.png](docs/screenshots/unscroll/11_language_sheet.png)
  - [12_setup_flow.png](docs/screenshots/unscroll/12_setup_flow.png) &middot; [13_break_preview_checkin.png](docs/screenshots/unscroll/13_break_preview_checkin.png) &middot; [14_break_preview_hard_block.png](docs/screenshots/unscroll/14_break_preview_hard_block.png) &middot; [15_thank_you_dialog.png](docs/screenshots/unscroll/15_thank_you_dialog.png) &middot; [16_settings_bottom.png](docs/screenshots/unscroll/16_settings_bottom.png)
- **Referensi Aplikasi Asli & Analisis**: [`docs/ORIGINAL_APP_ANALYSIS.md`](docs/ORIGINAL_APP_ANALYSIS.md) &middot; [`docs/screenshots/original/`](docs/screenshots/original/)

</details>

---

## Struktur Direktori

```
unscroll/
├── rust/
│   ├── build_android.ps1               # Script kompilasi Rust ke Android jniLibs
│   └── unscroll_core/
│       ├── Cargo.toml
│       └── src/lib.rs                  # FFI engine (SHA-256, mood, rules, unit tests)
├── lib/
│   ├── main.dart                       # Root app, tema Cyber Calm, dan navigasi awal
│   ├── core/
│   │   ├── constants/social_apps.dart  # Definisi 5 platform video pendek & package ID
│   │   ├── localization/               # String EN & ID + LocaleNotifier
│   │   └── theme/                      # AppPalette & AppTheme
│   ├── data/
│   │   ├── models/                     # AppRule & ScrollStat
│   │   └── repositories/               # AppRepository (SharedPreferences)
│   ├── services/
│   │   ├── rust_engine.dart            # Dart FFI bindings + fallback test harness
│   │   └── native_bridge.dart          # MethodChannel ("com.unscroll/native")
│   └── presentation/
│       ├── providers/                  # AppStateNotifier (Riverpod)
│       ├── onboarding/                 # OnboardingScreen & SetupFlowScreen
│       ├── dashboard/                  # DashboardScreen & CyberRingPainter
│       ├── settings/                   # BlocklistScreen & NumberSheet
│       ├── overlay_preview/            # OverlayPreviewDialog
│       └── widgets/                    # GlassWidgets, Brand, Disclosure, Sheets
├── android/app/src/main/
│   ├── AndroidManifest.xml             # Permission & deklarasi Accessibility/ForegroundService
│   ├── jniLibs/                        # Binary libunscroll_core.so (arm64-v8a, x86_64, armeabi-v7a)
│   ├── res/                            # Icon launcher adaptif, strings, accessibility config
│   └── kotlin/com/unscroll/unscroll/   # AccessibilityService, AppDetector, OverlayManager, Bridge
├── assets/
│   ├── brand/                          # Icon & SVG logo Unscroll
│   ├── fonts/                          # Inter & InterTight (OFL)
│   └── images/apps/                    # Icon aplikasi target
├── test/widget_test.dart               # Unit & widget test Flutter
└── docs/                               # Analisis aplikasi asli & seluruh screenshot
```

---

## Cara Build & Menjalankan Pengujian

1. **Jalankan Unit Test Rust & Kompilasi Library Android (opsional jika sudah ada di `jniLibs/`)**:
   ```powershell
   cd rust/unscroll_core
   cargo test
   # Atau build penuh untuk Android NDK:
   powershell -ExecutionPolicy Bypass -File rust/build_android.ps1
   ```

2. **Jalankan Test Flutter**:
   ```powershell
   flutter pub get
   flutter test
   ```

3. **Build APK Release**:
   ```powershell
   flutter build apk --release
   ```
   Output APK tersedia di `build/app/outputs/flutter-apk/app-release.apk`.
