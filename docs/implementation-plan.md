# UIKit Keyboard Foundation — Implementation Plan

This plan covers migrating `keyboard/` from the temporary SwiftUI `UIHostingController` prototype to pure **UIKit** (`UIInputViewController`), establishing the AOSP 4-row layout foundation, shift & symbols switching, key preview popups, and long-press actions.

> [!IMPORTANT]
> **Key Constraints (from `AGENTS.md`)**
> - No new SwiftUI views in the `keyboard` target; remove the existing SwiftUI prototype in `keyboard/KeyboardViewController.swift`.
> - `keyboard` does **not** enable `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` — annotate UIKit types explicitly with `@MainActor`.
> - Keep `RequestsOpenAccess = false`, preserve `NSExtensionPrincipalClass`, keep height constraint priority `< 1000` (e.g. `999`), and only show the globe key when `needsInputModeSwitchKey` is `true` wired to `handleInputModeList(from:with:)` with `.allTouchEvents`.
> - Because `apos.xcodeproj` uses `PBXFileSystemSynchronizedRootGroup`, new Swift files added inside `keyboard/` are automatically picked up by the `keyboard` target (no `project.pbxproj` edits needed).

---

## Architecture Overview

```mermaid
flowchart TD
    VC["KeyboardViewController\n(UIInputViewController)"] --> KV["KeyboardView\n(UIView + layout + touch routing)"]
    KV --> L["KeyboardLayout\n(modes, rows, key definitions, long-press map)"]
    KV --> KB["KeyButton\n(lightweight UIControl)"]
    KV --> G["Globe UIButton\n(handleInputModeList)"]
    KV --> P["KeyPopupView\n(single reusable overlay)"]
    VC --> Proxy["textDocumentProxy"]
```

Keeping the architecture small and direct avoids unnecessary abstraction while keeping layout updates, touch tracking, and popup rendering fast and predictable.

---

## Proposed Files (`keyboard/`)

### 1. `keyboard/KeyboardLayout.swift` *(new)*
Pure value types defining the AOSP keyboard layout and key metadata:
- **`KeyboardMode`**: `.letters`, `.symbols`, `.symbolsAlt`
- **`ShiftState`**: `.off`, `.on`, `.capsLock`
- **`KeyStyle`**: `.character`, `.functional`, `.primaryAction`
- **`KeyAction`**: `.character(String)`, `.shift`, `.backspace`, `.modeSwitch(KeyboardMode)`, `.space`, `.returnKey`, `.globe`
- **`KeyDefinition`**:
  - `primaryLabel: String`
  - `hintLabel: String?` (optional top-right corner hint, e.g. `1`–`0` on `q`–`p`)
  - `action: KeyAction`
  - `widthWeight: CGFloat` (10-unit grid: standard `1.0`, shift/backspace/123/return `1.5`, space `4.0` or `5.0`)
  - `style: KeyStyle`
  - `showsPopup: Bool` (true for character keys, false for functional/space/return/globe)
  - `longPressOptions: [String]` (alternates for picker)
- Static layout builder for:
  - **Letters**: `qwertyuiop`, `asdfghjkl` (centered 9-unit row), `[shift] zxcvbnm [backspace]`, `[?123] [globe?] [,] [space] [.] [return]`
  - **Symbols (`?123`)**: `1234567890`, `@#$_&-+()/`, `[=\<] * " ' : ; ! ? [backspace]`, `[ABC] [globe?] [,] [space] [.] [return]`
  - **Extended Symbols (`=\<`)**: ``~`|•√π÷×§∆``, `£¢€¥^°={}\`, `[?123] %©®™✓[] [backspace]`, `[ABC] [globe?] [,] [space] [.] [return]`
- Initial long-press character map (digits on top row `q–p`, common accented vowels on `a, e, i, o, u, c, n, s`, punctuation on `.`, `,`, `-`, `'`, `$`).

### 2. `keyboard/KeyButton.swift` *(new)*
Lightweight `@MainActor final class KeyButton: UIView`:
- Renders primary label (`UILabel`), optional hint label (`UILabel`), optional icon (`UIImageView`), and rounded keycap container (`UIView`).
- Supports `update(definition:shiftState:isHighlighted:)` so Shift toggles update existing key labels/icons in place without rebuilding the hierarchy.
- Dynamic light/dark appearance via system semantic colors (`.systemBackground`, `.secondarySystemFill`, `.systemGray3`, `.label`).
- Keep `isUserInteractionEnabled = false` on keys so `KeyboardView` coordinates touch tracking across character/functional keys (while keeping the Globe key as a dedicated `UIButton` with `.allTouchEvents`).

### 3. `keyboard/KeyPopupView.swift` *(new)*
Single reusable `@MainActor final class KeyPopupView: UIView` mounted in an overlay above the key rows:
- **Preview mode** (`showPreview(label:anchorFrame:containerBounds:)`): Shows an enlarged character pill centered directly above the pressed key.
- **Long-press picker mode** (`showOptions(_:anchorFrame:containerBounds:)`): Expands into a horizontal strip of alternate characters anchored above the key and clamped to the keyboard's horizontal bounds so edge keys (`q`, `p`, `,`, `.`) never clip off-screen.
- **Drag selection** (`updateSelection(at:)`): Highlights whichever option matches the current horizontal touch position and returns `selectedOption: String?` on release.
- **`hide()`**: Clears state and hides the overlay cleanly.

### 4. `keyboard/KeyboardView.swift` *(new)*
`@MainActor final class KeyboardView: UIView`:
- **Layout**: Uses direct frame calculation in `layoutSubviews()` (fast, zero Auto Layout constraint churn on mode switches or rotation). Computes `unit = availableWidth / 10`, reserves `16pt` top headroom above row 1 (`232pt` total height: `16pt` + 4 rows × `54pt`), centers row 2's 9 keys in `.letters`, and adjusts spacebar width (`4.0` vs `5.0`) when the globe key is visible.
- **State management**:
  - `mode: KeyboardMode = .letters`
  - `shiftState: ShiftState = .off`
  - `needsGlobe: Bool = false`
  - Double-tap Shift within ~`0.3s` activates `.capsLock`; tapping again returns to `.off`.
  - Typing a character while `.on` auto-resets to `.off`; `.capsLock` stays active.
- **Touch coordination** (`touchesBegan`, `touchesMoved`, `touchesEnded`, `touchesCancelled`):
  - Single active key tracking with forgiving hit-testing inside the keyboard bounds.
  - On touch down of a key with `showsPopup`: immediately shows `KeyPopupView` in preview mode.
  - Schedules a `Timer` (~`0.35s`) when the key has `longPressOptions`: if still held, switches `KeyPopupView` to picker mode and routes `touchesMoved` to `updateSelection(at:)`.
  - On touch down of **Backspace**: deletes one character immediately, then starts a repeat `Timer` (initial delay ~`0.4s`, repeat interval ~`0.08s`).
  - On touch up: inserts selected long-press option (if picker is active) or primary action, cancels timers, resets highlight, and hides popup.
  - On touch cancel: cancels timers, resets highlight, and hides popup without inserting text.
- **Globe key**: A dedicated `UIButton(type: .system)` inside `KeyboardView`, shown/hidden based on `needsGlobe`, configured by `KeyboardViewController` with `addTarget(self, action: #selector(handleInputModeList(from:with:)), for: .allTouchEvents)`.
- **Callbacks**: `var onInsertText: ((String) -> Void)?` and `var onDeleteBackward: (() -> Void)?`.

### 5. `keyboard/KeyboardViewController.swift` *(update)*
- Remove `import SwiftUI`, `import Combine`, `KeyboardState`, SwiftUI `KeyboardView`, `Key`, and `GlobeKey`.
- Host the new UIKit `KeyboardView` with pinned edges and a height constraint (`232pt`) at priority `999`.
- Connect `onInsertText` / `onDeleteBackward` to `textDocumentProxy`.
- Keep `needsGlobe` synchronized with `needsInputModeSwitchKey` in `viewWillLayoutSubviews()`.

---

## Implementation Phases

1. **UIKit Layout Foundation**
   - Add `KeyboardLayout.swift`, `KeyButton.swift`, and `KeyboardView.swift`.
   - Replace SwiftUI hosting in `KeyboardViewController.swift` with `KeyboardView`.
   - Verify exact 4-row AOSP geometry, top headroom, spacing, and conditional globe key.
2. **Layout Switching (Shift & Symbols)**
   - Wire single-tap Shift (`.off` ↔ `.on`), double-tap Caps Lock (`.capsLock`), and auto-unshift after character input.
   - Wire `?123` ↔ `=\<` ↔ `ABC` transitions and reset Shift cleanly when leaving `.letters`.
3. **Key Preview Popup**
   - Add `KeyPopupView.swift` in preview mode, positioned above the pressed key inside the overlay.
   - Ensure safe horizontal clamping for edge keys.
4. **Long-Press Actions**
   - Wire the long-press timer to expand `KeyPopupView` into the alternate-character picker with drag-to-select.
   - Add continuous delete repeat timer for Backspace.
   - Ensure timers are always invalidated on `touchesEnded`, `touchesCancelled`, and `deinit`.
5. **Build & Manual Verification**
   - Build `apos` and `keyboard` schemes for iOS Simulator.
   - Verify in a text field: typing, shift/caps-lock, symbols switching, globe switching, key preview popup visibility (especially top row), long-press picker selection + edge clamping, and backspace repeat.

---

## Confirmed Decisions

1. **Top-row popup headroom**: Yes — add `16pt` top padding above row 1 (`232pt` total height: `16pt` padding + 4 rows × `54pt`) so top-row popups stay inside the extension container bounds.
2. **Extended symbols (`=\<`)**: Yes — include all 3 layers (`ABC` / `?123` / `=\<`).
3. **Top-row digit hints**: Yes — show subtle `1–0` corner hints on `q–p` with digits available as the leading long-press option, following AOSP.
