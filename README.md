# APOS Keyboard

APOS stands for **AOSP Project for iOS**.

APOS Keyboard — a custom iOS keyboard extension whose layout follows Android's AOSP keyboard, built with UIKit.

## Goals

- Replicate Android AOSP's keyboard layout and typing ergonomics on iOS.
- Build the keyboard extension using **UIKit** (`UIInputViewController`) for responsive touch handling, predictable layout, and low memory overhead inside the iOS keyboard extension sandbox.
- Keep the extension privacy-friendly (`RequestsOpenAccess` is `false` by default).

## Project Structure

```text
apos/
├── apos/                         # Host iOS app (SwiftUI)
│   ├── aposApp.swift
│   ├── ContentView.swift
│   └── Assets.xcassets/
├── keyboard/                     # Custom keyboard app extension (UIKit)
│   ├── KeyboardViewController.swift
│   ├── KeyboardView.swift
│   ├── KeyboardToolbarView.swift
│   ├── KeyboardLayout.swift
│   ├── KeyButton.swift
│   ├── KeyPopupView.swift
│   └── Info.plist
├── keyboardTest/                 # Unit tests for layout logic (XCTest)
│   └── KeyboardLayoutTests.swift
├── docs/
│   ├── implementation-plan.md
│   └── keyboard_mapping.yaml     # Reference key mapping (LineageOS/AOSP)
└── apos.xcodeproj/               # Xcode project (apos & keyboard schemes)
```

- **`apos`** (`id.my.tudemaha.apos`): Minimal host application required by iOS to bundle and distribute the keyboard extension.
- **`keyboard`** (`id.my.tudemaha.apos.keyboard`): The `com.apple.keyboard-service` app extension implementing `KeyboardViewController`.

## Getting Started

### Requirements

- Xcode (project created on Xcode 27 / `IPHONEOS_DEPLOYMENT_TARGET = 17.6`)
- iOS Simulator or a physical iOS device (iPhone / iPad)

### Running

1. Open `apos.xcodeproj` in Xcode.
2. Select the **`apos`** scheme and run it on a simulator or device.
3. Enable the keyboard in **Settings → General → Keyboard → Keyboards → Add New Keyboard... → APOS Keyboard** (or via **Open Settings** inside the app).
4. Switch to it using the globe key (🌐) in any text input field.

### Building from CLI

```bash
xcodebuild -project apos.xcodeproj -scheme apos -destination 'generic/platform=iOS Simulator' build
```

## Features

- Pure **UIKit** `UIInputViewController` keyboard extension with manual frame layout on a 10-unit AOSP grid and transparent background matching the system keyboard backdrop (including iOS 26+ rounded chrome).
- **4 layout modes** (`KeyboardMode`):
  - `letters` / `primary` (QWERTY with shift, double-tap Caps Lock, auto-unshift, and top-row `1–0` digit hints)
  - `symbols` (`?123`, also auto-selected for `.numbersAndPunctuation`)
  - `symbolsAlt` / `symbols_alternative` (`=\<`)
  - `numberPad(needsDecimal:)` (auto-selected for `.numberPad`, `.asciiCapableNumberPad`, `.phonePad`, and `.decimalPad`, with `.` / globe / empty bottom-left slot)
  - Key mappings follow `docs/keyboard_mapping.yaml` (referenced from LineageOS LatinIME / AOSP).
- **Multi-touch tracking** with commit-on-next-touch to preserve typing order during fast two-thumb typing, plus `delaysTouchesBegan = false` for reliable edge-key (`q`, `a`, `p`, `⌫`) feedback.
- **Auto-capitalization** using `textDocumentProxy.autocapitalizationType` and `documentContextBeforeInput` (start of field, after newlines, and after `. ` / `! ` / `? `, without overriding Caps Lock).
- **Dynamic Return key icon** reflecting `textDocumentProxy.returnKeyType` (`search`, `send`, `go`, `done`, `next`, `default`).
- **Toolbar strip** (`KeyboardToolbarView`) with cursor left/right buttons and keyboard dismiss, reserving top headroom so top-row popups float cleanly inside bounds.
- Single reusable **key preview popup** and **long-press alternate picker** with drag-to-select and horizontal edge clamping.
- **Continuous backspace repeat** timer and conditional globe key (`needsInputModeSwitchKey`).
- **Host app setup & playground** (`apos/ContentView.swift`) with Settings shortcut, multiline typing area, Return key test fields, and numeric keyboard type test fields.
- **Unit tests** (`keyboardTest/KeyboardLayoutTests.swift`) verifying 10-unit grid alignment, shift state, globe key visibility, mode switching, popup flags, and number pad layout.

## Planned / Not Yet Implemented

- [x] Pure UIKit 3-layer AOSP/LineageOS keyboard layout
- [x] Number pad mode (`.numberPad`, `.decimalPad`, `.phonePad`, `.asciiCapableNumberPad`)
- [x] Multi-touch tracking & typing-order commit
- [x] Auto-capitalization (`textDocumentProxy` context)
- [x] Dynamic Return key icon (`returnKeyType`)
- [x] Key preview popup & long-press alternate picker
- [x] Toolbar strip (cursor left/right & dismiss)
- [x] Continuous backspace repeat
- [x] Host app setup guide & typing playground
- [x] Unit tests (`keyboardTest`)
- [ ] Word suggestions strip
- [ ] Spacebar swipe cursor control
- [ ] Double-space to period (`. `)
- [ ] Typing sound & haptic feedback (requires Full Access + App Group)
- [ ] `clipboard_paste` and `emoji`

## Not Implemented

- Backspace acceleration

## License

This project is licensed under the **Apache License 2.0** — see [LICENSE](LICENSE) for details.

## Attribution & Disclaimer

- Keyboard layout and symbol/long-press mappings (`docs/keyboard_mapping.yaml`) are inspired by and referenced from:
  - **Android Open Source Project (AOSP)** [`platform/packages/inputmethods/LatinIME`](https://android.googlesource.com/platform/packages/inputmethods/LatinIME) (Apache License 2.0)
  - **LineageOS** [`android_packages_inputmethods_LatinIME`](https://github.com/LineageOS/android_packages_inputmethods_LatinIME) (Apache License 2.0)
- **APOS Keyboard** is an independent project and is **not affiliated with, endorsed by, or sponsored by Google LLC, AOSP, or LineageOS**. "Android" is a trademark of Google LLC.
