# App Inventory — `migii-all-in-one` (4-in-1 EUP / Migii Exam-Prep Suite)

> **Target Hardware & OS**: iPhone XS Max (`414×896 pt @3x`, A12 Bionic `arm64`, Notch `44 pt` top / `34 pt` bottom, 60 Hz OLED, 4 GB RAM) running **iOS 16.1.1**.
> **FairPlay Decryption Gate**: **PASS — DECRYPTED (`cryptid == 0`)** verified across all 4 source `.ipa` binaries and embedded Flutter frameworks (`LC_ENCRYPTION_INFO_64`).

---

## 1. Source Artifacts Overview (`IPA/test-app/`)

| # | Track | Source IPA | Original Bundle ID | Version (Build) | Executable & Size | Architecture / `cryptid` / MinOS | Runtime Stack |
|---|---|---|---|---|---|---|---|
| 1 | **HSK** | `Migii HSK-2.0.7.ipa` (42.46 MB) | `com.eup.migiihsk` | `2.0.7` (`123`) | `Migii HSK` (15.63 MB) | `arm64` (`0x100000c`) · **`cryptid = 0`** · Mach-O MinOS `14.0.0` (Plist `10.0`) | Native Swift + UIKit (`SnapKit`, `Alamofire`, `SwiftTheme`, `SQLite.swift`, `Lottie`, `Koloda`, `FSPagerView`) |
| 2 | **JLPT** | `Migii JLPT-6.3.1.ipa` (187.68 MB) | `com.eup.mytest` | `6.3.1` (`450`) | `Migii` (48.33 MB) | `arm64` (`0x100000c`) · **`cryptid = 0`** · Mach-O MinOS `13.0.0` (Plist `10.0`) | Native Swift + UIKit (`RxSwift`, `RxCocoa`, `SnapKit`, `Alamofire`, `DGCharts`, `FSCalendar`, `SQLite.swift`, `Koloda`) |
| 3 | **TOEIC** | `Migii TOEIC®-2.0.0.ipa` (21.71 MB) | `com.eup.migiitoeic` | `2.0.0` (`105`) | `Migii TOEIC®` (14.80 MB) | `arm64` (`0x100000c`) · **`cryptid = 0`** · Mach-O MinOS `15.0.0` (Plist `10.0`) | Native Swift + UIKit (`SnapKit`, `Alamofire`, `SwiftTheme`, `SQLite.swift`, `Lottie`, `Koloda`, `FSPagerView`) |
| 4 | **TOPIK** | `Migii TOPIK-1.8.32.ipa` (127.18 MB) | `eup.mobi.migiitopik` | `1.8.32` (`191`) | `Runner` (52.93 MB) + `App.framework/App` (19.19 MB) + `Flutter.framework/Flutter` (9.32 MB) | `arm64` (`0x100000c`) · **`cryptid = 0` on all 3** · Mach-O MinOS `12.0.0` (Plist `10.0`) | Flutter / Dart AOT (`package:migiitopikflutter/*`, 499 Dart files, `flutter_assets/` with 958 PNGs, 379 SVGs, 82 WebPs) |

---

## 2. Mach-O & Framework Security / Decryption Evidence

Verified directly from `LC_ENCRYPTION_INFO_64` (`0x2C`) and `LC_BUILD_VERSION` (`0x32`) load commands (full dump in `analysis/metadata/macho-headers.txt`):

- **`Migii HSK`**: `cputype = 0x100000c` (`arm64`), `ncmds = 156`, `cryptid = 0`, `platform = 2` (`IOS`), `minos = 14.0.0`, `sdk = 18.2.0`.
- **`Migii` (JLPT)**: `cputype = 0x100000c` (`arm64`), `ncmds = 184`, `cryptid = 0`, `platform = 2` (`IOS`), `minos = 13.0.0`, `sdk = 26.4.0`.
- **`Migii TOEIC®`**: `cputype = 0x100000c` (`arm64`), `ncmds = 141`, `cryptid = 0`, `platform = 2` (`IOS`), `minos = 15.0.0`, `sdk = 26.2.0`.
- **`Runner` (TOPIK)**: `cputype = 0x100000c` (`arm64`), `ncmds = 168`, `cryptid = 0`, `platform = 2` (`IOS`), `minos = 12.0.0`, `sdk = 17.5.0`.
- **`App.framework/App` (TOPIK Dart AOT)**: `cputype = 0x100000c` (`arm64`), `ncmds = 17`, `cryptid = 0`, `platform = 2` (`IOS`), `minos = 12.0.0`, `sdk = 17.5.0`.
- **`Flutter.framework/Flutter` (TOPIK Engine)**: `cputype = 0x100000c` (`arm64`), `ncmds = 29`, `cryptid = 0`, `platform = 2` (`IOS`), `minos = 12.0.0`, `sdk = 17.0.0`.

---

## 3. Extracted & Bundled Original Resources

Total extracted fonts and bundled curriculum/question/tip JSON datasets copied to `ios-app/Sources/Resources/`: **5.12 MB** (all JSONs syntax-validated with `json.loads` and SHA-256 recorded in `analysis/ASSETS-SHA256.txt`):

### Bundled Fonts (`Sources/Resources/Fonts/`, registered in `Info.plist` `UIAppFonts`)
- `SVN-AVO.TTF`, `SVN-AVO-BOLD.TTF`, `SVN-AVO-ITALIC.TTF` (shared EUP/Migii primary UI font across HSK, JLPT, TOEIC, TOPIK)
- `Play-Regular.ttf`, `Play-Bold.ttf` (Migii numeric/score font from HSK)
- `MigiiSerif-Bold.ttf` (Migii display serif from TOEIC)

### Bundled Original Datasets (`Sources/Resources/BundledData/`, mounted as folder reference)
- **HSK (`BundledData/hsk/`)**:
  - `dataJsonHSK.json` (81.1 KB): All 6 HSK levels (`nameHSK: 1...6`), `listen` / `read` / `write` types, exact `idKind` (`110001`..`630001`), VN/EN names, descriptions, and multi-language instructions.
  - `dataJsonHSKK.json` (45.1 KB): All 4 HSKK speaking levels (`3...6` / Elementary, Intermediate, Advanced) with speaking question kinds (`HSKKSC1`...).
  - `data_tips_vi.json` (69.4 KB), `data_tips_en.json` (62.6 KB), `data_tips_hskk_vi.json` (18.3 KB), `data_tips_hskk_en.json` (15.7 KB).
- **JLPT (`BundledData/jlpt/`)**:
  - `dataMyTestVN.json` (3.6 KB), `dataMyTestEN.json` (3.4 KB): Complete `N5`–`N1` Mondai tree (`Vocabulary`, `Grammar`, `Read`, `Listen`).
  - `tips_vn.json`, `tips_en.json`, `knowledge_vn.json`, `knowledge_en.json`, `strategy_vn.json`, `strategy_en.json`.
  - `json_summary_alphabet.json` (6.6 KB): 51 Kana (`あ/ア`..`ん/ン`) with Romaji & rows.
  - `json_test.json` (160.4 KB): 142 Kanji/Kana stroke-order SVG paths (`kvg:StrokePaths_*`).
  - `ikanji.txt` (40.8 KB): Semicolon-delimited Kanji, English meaning, and Vietnamese mnemonic database.
- **TOEIC (`BundledData/toeic/`)**:
  - `dataMigiiVN.json` (14.5 KB), `dataMigiiEN.json` (13.1 KB): Complete `Listening` (Part 1–4), `Reading` (Part 5–7), `Speaking`, `Writing` structure.
  - `cau-hoi.json` (289.1 KB): **1,531** TOEIC questions (`P1`–`P7`) with stem, options, answer, and skill type tag.
  - `loi-giai.json` (1,830.4 KB): **1,519** structured explanations (`chot`, `can_cu`, `the`, `tu_vung`, `dich`, `phuong_an`).
  - `item-doan.json` (104.7 KB): **1,147** passage grouping items for Part 6 & Part 7.
  - `the.json` (39.7 KB): **89** grammar & strategy rule cards (`ma`, `loai`, `nhom`, `ten`, `noi_dung`, `vd_dung`, `vd_sai`).
  - `bank.json` (50.8 KB): Diagnostic bank (`P1`–`P7`, difficulty levels, transcripts/TTS).
- **TOPIK (`BundledData/topik/`)**:
  - `practice_sections.json` (180.8 KB): TOPIK I (`levelTopik: 1`), TOPIK II (`levelTopik: 2`), EPS-TOPIK (`levelTopik: 3`) with multi-locale `name` & `description`.
  - `topik_info_vi.json` (21.2 KB), `topik_info_en.json` (15.8 KB): Official exam structure & scoring guide HTML sections.
  - `dataExpExam.json` (1,506.5 KB): Real candidate exam experiences across 15 languages (`vi`, `en`, etc.).
  - `schedule_test_en.json` (1.0 KB): Official TOPIK test & registration calendar.

---

## 4. Omitted Third-Party Ad / Telemetry / Paywall SDKs

To guarantee iPhone XS Max 4 GB RAM efficiency, zero tracking, and standalone offline/online execution without App Store receipt traps, the following third-party SDKs from the original IPAs are intentionally omitted:
- Ad Networks: `AppLovinSDK`, `InMobiSDK`, `PAGAdSDK`, `FBAudienceNetwork`, `GoogleMobileAds`
- Attribution / Telemetry: `TikTokBusinessSDK`, `FBAEMKit`, `FBSDKCoreKit`, `FirebaseAnalytics`, `FirebaseCrashlytics`, `FirebasePerformance`, `Sentry`
- IAP Paywalls: `SwiftyStoreKit`, `in_app_purchase_storekit` (all study modes unlocked cleanly)
