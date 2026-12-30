# apos

**AOSP Project for iOS** — a custom iOS keyboard extension whose layout follows Android's AOSP keyboard, built with UIKit.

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
│   ├── KeyboardLayout.swift
│   ├── KeyButton.swift
│   ├── KeyPopupView.swift
│   └── Info.plist
├── docs/
│   ├── implementation-plan.md
│   └── keyboard_mapping.yaml     # Reference key mapping (LineageOS/AOSP)
└── apos.xcodeproj/               # Xcode project (apos & keyboard schemes)
```

- **`apos`** (`id.my.tudemaha.apos`): Minimal host application required by iOS to bundle and distribute the keyboard extension.
- **`keyboard`** (`id.my.tudemaha.apos.keyboard`): The `com.apple.keyboard-service` app extension implementing `KeyboardViewController`.

## Getting Started

### Requirements

- Xcode (project created on Xcode 17 / `IPHONEOS_DEPLOYMENT_TARGET = 17.6`)
- iOS Simulator or a physical iOS device (iPhone / iPad)

### Running

1. Open `apos.xcodeproj` in Xcode.
2. Select the **`apos`** scheme and run it on a simulator or device.
3. Enable the keyboard in **Settings → General → Keyboard → Keyboards → Add New Keyboard... → apos / keyboard**.
4. Switch to it using the globe key (🌐) in any text input field.

### Building from CLI

```bash
xcodebuild -project apos.xcodeproj -scheme apos -destination 'generic/platform=iOS Simulator' build
```

## Features

- Pure **UIKit** `UIInputViewController` keyboard extension with manual frame layout on a 10-unit AOSP grid.
- **3 layers** following `docs/keyboard_mapping.yaml` (referenced from LineageOS LatinIME / AOSP):
  - `primary` (QWERTY with shift, double-tap Caps Lock, auto-unshift, and top-row `1–0` digit hints)
  - `symbols` (`?123`)
  - `symbols_alternative` (`= \ <`)
- **Auto-capitalization** using `textDocumentProxy.autocapitalizationType` and `documentContextBeforeInput` (start of field, after newlines, and after `. ` / `! ` / `? `, without overriding Caps Lock).
- Single reusable **key preview popup** and **long-press alternate picker** with drag-to-select and horizontal edge clamping.
- **Continuous backspace repeat** timer and conditional globe key (`needsInputModeSwitchKey`).

## Planned / Not Yet Implemented

- Automated tests
- Word suggestions / toolbar strip
- Haptic feedback
- Non-character long-press actions (`clipboard_paste`, `emoji`)
