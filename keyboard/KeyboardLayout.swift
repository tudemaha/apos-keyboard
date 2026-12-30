//
//  KeyboardLayout.swift
//  keyboard
//
//  Created by Tude Maha on 28/12/2026.
//

import CoreGraphics

enum KeyboardLayout {
    static let standardUnitsPerRow: CGFloat = 10.0
    
    static func rows(
        mode: KeyboardMode,
        shiftState: ShiftState,
        needsGlobe: Bool
    ) -> [[KeyDefinition]] {
        switch mode {
        case .letters:
            let upper = shiftState.isUppercased
            
            let row0 = "qwertyuiop".enumerated().map { index, ch in
                let label = upper ? ch.uppercased() : String(ch)
                let digit = String((index + 1) % 10)
                return KeyDefinition(
                    primaryLabel: label,
                    hintLabel: digit,
                    action: .character(label),
                    widthWeight: 1.0,
                    style: .character,
                    showsPopup: true,
                    longPressOptions: [digit]
                )
            }
            
            let row1 = "asdfghjkl".map { ch in
                let label = upper ? ch.uppercased() : String(ch)
                return KeyDefinition(
                    primaryLabel: label,
                    hintLabel: nil,
                    action: .character(label),
                    widthWeight: 1.0,
                    style: .character,
                    showsPopup: true,
                    longPressOptions: []
                )
            }
            
            let shiftKey = KeyDefinition(
                primaryLabel: "",
                hintLabel: nil,
                action: .shift,
                widthWeight: 1.5,
                style: .functional,
                showsPopup: false,
                longPressOptions: []
            )
            
            let row2Letters = "zxcvbnm".map { ch in
                let label = upper ? ch.uppercased() : String(ch)
                return KeyDefinition(
                    primaryLabel: label,
                    hintLabel: nil,
                    action: .character(label),
                    widthWeight: 1.0,
                    style: .character,
                    showsPopup: true,
                    longPressOptions: []
                )
            }
            
            let backspace = KeyDefinition(
                primaryLabel: "",
                hintLabel: nil,
                action: .backspace,
                widthWeight: 1.5,
                style: .functional,
                showsPopup: false,
                longPressOptions: []
            )
            
            let row2 = [shiftKey] + row2Letters + [backspace]
            
            var row3: [KeyDefinition] = [
                KeyDefinition(
                    primaryLabel: "?123",
                    hintLabel: nil,
                    action: .modeSwitch(.symbols),
                    widthWeight: 1.5,
                    style: .functional,
                    showsPopup: false,
                    longPressOptions: []
                )
            ]
            
            if needsGlobe {
                row3.append(
                    KeyDefinition(
                        primaryLabel: "",
                        hintLabel: nil,
                        action: .globe,
                        widthWeight: 1.0,
                        style: .functional,
                        showsPopup: false,
                        longPressOptions: []
                    )
                )
            }
            
            row3 += [
                KeyDefinition(
                    primaryLabel: ",",
                    hintLabel: nil,
                    action: .character(","),
                    widthWeight: 1.0,
                    style: .functional,
                    showsPopup: true,
                    longPressOptions: []
                ),
                KeyDefinition(
                    primaryLabel: " ",
                    hintLabel: nil,
                    action: .space,
                    widthWeight: needsGlobe ? 4.0 : 5.0,
                    style: .character,
                    showsPopup: false,
                    longPressOptions: []
                ),
                KeyDefinition(
                    primaryLabel: ".",
                    hintLabel: nil,
                    action: .character("."),
                    widthWeight: 1.0,
                    style: .functional,
                    showsPopup: true,
                    longPressOptions: []
                ),
                KeyDefinition(
                    primaryLabel: "",
                    hintLabel: nil,
                    action: .returnKey,
                    widthWeight: 1.5,
                    style: .primaryAction,
                    showsPopup: false,
                    longPressOptions: []
                )
            ]
            
            return [row0, row1, row2, row3]
        case .symbols:
            return []
        case .symbolsAlt:
            return []
        }
    }
}

enum KeyboardMode: Equatable {
    case letters
    case symbols
    case symbolsAlt
}

enum ShiftState: Equatable {
    case off
    case on
    case capsLock
    var isUppercased: Bool { self != .off }
}

enum KeyStyle: Equatable {
    case character
    case functional
    case primaryAction
}

enum KeyAction: Equatable {
    case character(String)
    case shift
    case backspace
    case modeSwitch(KeyboardMode)
    case space
    case returnKey
    case globe
}

struct KeyDefinition: Equatable {
    let primaryLabel: String
    let hintLabel: String?
    let action: KeyAction
    let widthWeight: CGFloat
    let style: KeyStyle
    let showsPopup: Bool
    let longPressOptions: [String]
}
