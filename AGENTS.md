# AGENTS.md

Guidance for AI coding agents working in the `apos` repository.

## Project Overview

- **apos** (AOSP Project for iOS) is an early **proof-of-concept** custom iOS keyboard extension whose layout follows Android's AOSP keyboard.
- **Tech stack direction**: Build the **keyboard extension with UIKit** (`UIInputViewController`). Do not introduce new SwiftUI views into the `keyboard` target; migrate existing SwiftUI prototype code in `keyboard/KeyboardViewController.swift` toward UIKit when asked to work on the keyboard UI.
- The host app (`apos/`) is a minimal SwiftUI app required to package the extension.

## Repository Layout

- `apos/` — Host app target (`apos`, bundle ID `id.my.tudemaha.apos`).
- `keyboard/` — Keyboard app extension target (`keyboard`, bundle ID `id.my.tudemaha.apos.keyboard`).
  - `keyboard/KeyboardViewController.swift` — Extension principal class (`KeyboardViewController: UIInputViewController`).
  - `keyboard/Info.plist` — Extension metadata (`com.apple.keyboard-service`, `RequestsOpenAccess = false`).
- `apos.xcodeproj/` — Uses **Xcode file-system synchronized root groups** (`PBXFileSystemSynchronizedRootGroup`) for both `apos/` and `keyboard/`. Adding or removing Swift files in those folders automatically updates Xcode targets—avoid hand-editing `project.pbxproj` unless changing build settings or exception sets (e.g. `Info.plist`).

## Build Settings & Constraints

- `IPHONEOS_DEPLOYMENT_TARGET = 17.6`
- `SWIFT_VERSION = 5.0`
- `SWIFT_APPROACHABLE_CONCURRENCY = YES`
- `SWIFT_UPCOMING_FEATURE_MEMBER_IMPORT_VISIBILITY = YES`
- `TARGETED_DEVICE_FAMILY = "1,2"` (supports iPhone and iPad)
- **Actor isolation difference**: `apos` sets `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`, while `keyboard` does not. Be explicit with `@MainActor` or UI thread safety in `keyboard/` when needed.
- **Keyboard extension constraints**:
  - Keep `RequestsOpenAccess = false` unless explicitly requested. Do not add network calls or shared-container dependencies assuming Open Access.
  - Only show the globe/input-mode-switch key when `needsInputModeSwitchKey` is `true`, and wire it to `handleInputModeList(from:with:)` with `.allTouchEvents`.
  - Use `textDocumentProxy` for text insertion, deletion, and reading surrounding context.
  - Keep keyboard height constraints flexible (use priority `< 1000`, e.g., `999`) to avoid Auto Layout conflicts with the system input view container.
  - Keep memory usage and startup time low; iOS aggressively terminates keyboard extensions that exceed memory limits.

## Build & Verify Commands

Build the host app and embedded keyboard extension for the simulator:

```bash
xcodebuild -project apos.xcodeproj -scheme apos -destination 'generic/platform=iOS Simulator' build
```

Build only the keyboard extension:

```bash
xcodebuild -project apos.xcodeproj -scheme keyboard -destination 'generic/platform=iOS Simulator' build
```

There are currently no test targets in `apos.xcodeproj`.

## Working Conventions

- Keep changes small, focused, and appropriate for a proof of concept—avoid speculative abstractions or over-engineering.
- Prefer direct UIKit components (`UIView`, `UIControl`/`UIButton`, Auto Layout or manual frame layout where performance matters) for keyboard keys and rows.
- Follow AOSP keyboard layout conventions (e.g., 4-row layout, shift/backspace widths, `,` and `.` flanking spacebar, symbols layer) unless specified otherwise.
- When editing `KeyboardViewController.swift` or adding files in `keyboard/`, do not break `NSExtensionPrincipalClass` (`$(PRODUCT_MODULE_NAME).KeyboardViewController`).
