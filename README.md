# Migii All-in-One (iOS 16.1.1 / iPhone XS Max)

Unified 1:1 native SwiftUI/UIKit rebuild combining **Migii HSK (2.0.7)**, **Migii JLPT (6.3.1)**, **Migii TOEIC® (2.0.0)**, and **Migii TOPIK (1.8.32)** into a single iOS 16.0+ (`arm64`) application under `apps/migii-all-in-one/`.

## Target Device & Build Configuration
- **Device**: iPhone XS Max (`414×896 pt @3x`, A12 `arm64`, Notch safe areas)
- **OS**: iOS 16.1.1 (`IPHONEOS_DEPLOYMENT_TARGET: "16.0"`, `SWIFT_VERSION: "5.0"`)
- **Project SSOT**: `apps/migii-all-in-one/ios-app/project.yml` (XcodeGen)

## Automatic GitHub Actions `.ipa` Build
Every push to `main` (or manual dispatch of **Actions → `iOS 16.1.1 (iPhone XS Max) Build & Unsigned IPA CI`**) runs:
1. `python3 tools/verify-ios-parity.py migii-all-in-one --ci`
2. `xcodegen generate` & Simulator XCTests (`MigiiAllInOneTests`)
3. Unsigned `iphoneos` `arm64` Release build + inside-out ad-hoc signing
4. Direct `.ipa` publish to **GitHub Releases (`latest-migii-all-in-one`)** (`migii-all-in-one-ios16.1.1-arm64.ipa`) for **TrollStore 2**, **Sideloadly**, **AltStore**, or **SideStore**.
