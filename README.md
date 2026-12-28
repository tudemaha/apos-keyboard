# apos

**AOSP Project for iOS** — a custom iOS keyboard extension whose layout follows Android's AOSP keyboard, built with UIKit.

> [!NOTE]
> This project is currently in an early proof-of-concept stage.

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
│   └── Info.plist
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

## Current Status (Proof of Concept)

- Basic `UIInputViewController` wired up with QWERTY, shift, symbols (`123`), comma, space, period, backspace, return, and conditional globe key (`needsInputModeSwitchKey`).
- Currently uses a temporary SwiftUI `UIHostingController` prototype inside `KeyboardViewController.swift`; migrating the keyboard UI to pure **UIKit** is the planned direction.
- No tests, word suggestions, haptics, or long-press popups yet.
