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
            return primaryRows(shiftState: shiftState, needsGlobe: needsGlobe)
        case .symbols:
            return symbolRows(needsGlobe: needsGlobe)
        case .symbolsAlt:
            return symbolAltRows(needsGlobe: needsGlobe)
        case .numberPad(let needsDecimal):
            return numberPadRows(needsDecimal: needsDecimal, needsGlobe: needsGlobe)
        }
    }

    // MARK: - Primary (docs/keyboard_mapping.yaml -> primary)

    private static func primaryRows(
        shiftState: ShiftState,
        needsGlobe: Bool
    ) -> [[KeyDefinition]] {
        let upper = shiftState.isUppercased

        let row0 = primaryLetterRow(
            [
                ("q", "1", ["1"]),
                ("w", "2", ["2"]),
                ("e", "3", ["3", "é", "è", "ê", "ë", "ē"]),
                ("r", "4", ["4"]),
                ("t", "5", ["5"]),
                ("y", "6", ["6"]),
                ("u", "7", ["7", "ú", "û", "ü", "ù", "ū"]),
                ("i", "8", ["8", "í", "î", "ï", "ī", "ì"]),
                ("o", "9", ["9", "ó", "ô", "ö", "ò", "œ", "ø", "ō", "õ"]),
                ("p", "0", ["0"])
            ],
            upper: upper
        )

        let row1 = primaryLetterRow(
            [
                ("a", nil, ["@", "à", "á", "â", "ä", "æ", "ã", "å", "ā"]),
                ("s", nil, ["#", "ß"]),
                ("d", nil, ["$"]),
                ("f", nil, ["%"]),
                ("g", nil, ["&"]),
                ("h", nil, ["-"]),
                ("j", nil, ["+"]),
                ("k", nil, ["("]),
                ("l", nil, [")"])
            ],
            upper: upper
        )

        let row2Letters = primaryLetterRow(
            [
                ("z", nil, ["*"]),
                ("x", nil, ["\""]),
                ("c", nil, ["'", "ç"]),
                ("v", nil, [":"]),
                ("b", nil, [";"]),
                ("n", nil, ["!", "ñ"]),
                ("m", nil, ["?"])
            ],
            upper: upper
        )

        let shiftKey = KeyDefinition(
            primaryLabel: "",
            hintLabel: nil,
            action: .shift,
            widthWeight: 1.5,
            style: .functional,
            showsPopup: false,
            longPressOptions: []
        )

        let row2 = [shiftKey] + row2Letters + [deleteKey()]

        let row3 = bottomRow(
            modeLabel: "?123",
            targetMode: .symbols,
            leftKey: ",",
            leftLongPress: [],
            rightKey: ".",
            rightLongPress: [",", "?", "!", "#", ")", "(", "/", ";", "'", "@", ":", "-", "\"", "+", "%", "&"],
            needsGlobe: needsGlobe
        )

        return [row0, row1, row2, row3]
    }

    // MARK: - Symbols (docs/keyboard_mapping.yaml -> symbols)

    private static func symbolRows(needsGlobe: Bool) -> [[KeyDefinition]] {
        let row0 = symbolRow([
            ("1", nil, ["¹", "½", "⅓", "¼", "⅛"]),
            ("2", nil, ["²", "⅔"]),
            ("3", nil, ["³", "¾", "⅜"]),
            ("4", nil, ["⁴"]),
            ("5", nil, ["⅝"]),
            ("6", nil, []),
            ("7", nil, ["⅞"]),
            ("8", nil, []),
            ("9", nil, []),
            ("0", nil, ["ⁿ", "∅"])
        ])

        let row1 = symbolRow([
            ("@", nil, []),
            ("#", nil, []),
            ("$", nil, ["¢", "£", "€", "¥", "₱"]),
            ("_", nil, []),
            ("&", nil, []),
            ("-", nil, ["_", "–", "—", "·"]),
            ("+", nil, ["±"]),
            ("(", nil, ["<", "{", "["]),
            (")", nil, [">", "}", "]"]),
            ("/", nil, [])
        ])

        let row2Symbols = symbolRow([
            ("*", nil, ["†", "‡", "★"]),
            ("\"", nil, ["„", "“", "”", "«", "»"]),
            ("'", nil, ["‚", "‘", "’", "‹", "›"]),
            (":", nil, []),
            (";", nil, []),
            ("!", nil, ["¡"]),
            ("?", nil, ["¿"])
        ])

        let altKey = KeyDefinition(
            primaryLabel: "= \\ <",
            hintLabel: nil,
            action: .modeSwitch(.symbolsAlt),
            widthWeight: 1.5,
            style: .functional,
            showsPopup: false,
            longPressOptions: []
        )

        let row2 = [altKey] + row2Symbols + [deleteKey()]

        let row3 = bottomRow(
            modeLabel: "ABC",
            targetMode: .letters,
            leftKey: ",",
            leftLongPress: [],
            rightKey: ".",
            rightLongPress: ["…"],
            needsGlobe: needsGlobe
        )

        return [row0, row1, row2, row3]
    }

    // MARK: - Symbols Alternative (docs/keyboard_mapping.yaml -> symbols_alternative)

    private static func symbolAltRows(needsGlobe: Bool) -> [[KeyDefinition]] {
        let row0 = symbolRow([
            ("~", nil, []),
            ("`", nil, []),
            ("|", nil, []),
            ("•", nil, ["♪", "♥", "♠", "♦", "♣"]),
            ("√", nil, []),
            ("π", nil, ["Π"]),
            ("÷", nil, []),
            ("×", nil, []),
            ("¶", nil, ["§"]),
            ("∆", nil, [])
        ])

        let row1 = symbolRow([
            ("£", nil, []),
            ("¢", nil, []),
            ("€", nil, []),
            ("¥", nil, []),
            ("^", nil, ["↑", "↓", "←", "→"]),
            ("°", nil, ["′", "″"]),
            ("=", nil, ["≠", "≈", "∞"]),
            ("{", nil, []),
            ("}", nil, []),
            ("\\", nil, [])
        ])

        let row2Symbols = symbolRow([
            ("%", nil, ["‰"]),
            ("©", nil, []),
            ("®", nil, []),
            ("™", nil, []),
            ("℅", nil, []),
            ("[", nil, []),
            ("]", nil, [])
        ])

        let backToSymbolsKey = KeyDefinition(
            primaryLabel: "?123",
            hintLabel: nil,
            action: .modeSwitch(.symbols),
            widthWeight: 1.5,
            style: .functional,
            showsPopup: false,
            longPressOptions: []
        )

        let row2 = [backToSymbolsKey] + row2Symbols + [deleteKey()]

        let row3 = bottomRow(
            modeLabel: "ABC",
            targetMode: .letters,
            leftKey: "<",
            leftLongPress: ["‹", "≤", "«"],
            rightKey: ">",
            rightLongPress: ["›", "≥", "»"],
            needsGlobe: needsGlobe
        )

        return [row0, row1, row2, row3]
    }

    // MARK: Number Rows
    private static func numberPadRows(needsDecimal: Bool, needsGlobe: Bool) -> [[KeyDefinition]] {
        let col = standardUnitsPerRow / 3.0
        
        func digitKey(_ label: String) -> KeyDefinition {
            KeyDefinition(
                primaryLabel: label,
                hintLabel: nil,
                action: .character(label),
                widthWeight: col,
                style: .character,
                showsPopup: false,
                longPressOptions: []
            )
        }
        
        let row0 = ["1", "2", "3"].map(digitKey)
        let row1 = ["4", "5", "6"].map(digitKey)
        let row2 = ["7", "8", "9"].map(digitKey)
        
        let bottomLeft: KeyDefinition
        if needsDecimal {
            bottomLeft = KeyDefinition(
                primaryLabel: ".",
                hintLabel: nil,
                action: .character("."),
                widthWeight: col,
                style: .functional,
                showsPopup: false,
                longPressOptions: []
            )
        } else if needsGlobe {
            bottomLeft = KeyDefinition(
                primaryLabel: "",
                hintLabel: nil,
                action: .globe,
                widthWeight: col,
                style: .functional,
                showsPopup: false,
                longPressOptions: []
            )
        } else {
            bottomLeft = KeyDefinition(
                primaryLabel: "",
                hintLabel: nil,
                action: .none,
                widthWeight: col,
                style: .functional,
                showsPopup: false,
                longPressOptions: []
            )
        }
        
        let delete = KeyDefinition(
            primaryLabel: "",
            hintLabel: nil,
            action: .backspace,
            widthWeight: col,
            style: .functional,
            showsPopup: false,
            longPressOptions: []
        )
        
        let row3 = [bottomLeft, digitKey("0"), delete]
        return [row0, row1, row2, row3]
    }
    
    // MARK: - Helpers

    private static func primaryLetterRow(
        _ specs: [(label: String, hint: String?, longPress: [String])],
        upper: Bool
    ) -> [KeyDefinition] {
        specs.map { spec in
            let label = upper ? spec.label.uppercased() : spec.label
            let longPress = spec.longPress.map { option in
                upper && option.first?.isLetter == true ? option.uppercased() : option
            }
            return KeyDefinition(
                primaryLabel: label,
                hintLabel: spec.hint,
                action: .character(label),
                widthWeight: 1.0,
                style: .character,
                showsPopup: true,
                longPressOptions: longPress
            )
        }
    }

    private static func symbolRow(
        _ specs: [(label: String, hint: String?, longPress: [String])]
    ) -> [KeyDefinition] {
        specs.map { spec in
            KeyDefinition(
                primaryLabel: spec.label,
                hintLabel: spec.hint,
                action: .character(spec.label),
                widthWeight: 1.0,
                style: .character,
                showsPopup: true,
                longPressOptions: spec.longPress
            )
        }
    }

    private static func deleteKey() -> KeyDefinition {
        KeyDefinition(
            primaryLabel: "",
            hintLabel: nil,
            action: .backspace,
            widthWeight: 1.5,
            style: .functional,
            showsPopup: false,
            longPressOptions: []
        )
    }

    private static func bottomRow(
        modeLabel: String,
        targetMode: KeyboardMode,
        leftKey: String,
        leftLongPress: [String],
        rightKey: String,
        rightLongPress: [String],
        needsGlobe: Bool
    ) -> [KeyDefinition] {
        var row: [KeyDefinition] = [
            KeyDefinition(
                primaryLabel: modeLabel,
                hintLabel: nil,
                action: .modeSwitch(targetMode),
                widthWeight: 1.5,
                style: .functional,
                showsPopup: false,
                longPressOptions: []
            )
        ]

        if needsGlobe {
            row.append(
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

        row += [
            KeyDefinition(
                primaryLabel: leftKey,
                hintLabel: nil,
                action: .character(leftKey),
                widthWeight: 1.0,
                style: .functional,
                showsPopup: true,
                longPressOptions: leftLongPress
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
                primaryLabel: rightKey,
                hintLabel: nil,
                action: .character(rightKey),
                widthWeight: 1.0,
                style: .functional,
                showsPopup: true,
                longPressOptions: rightLongPress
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

        return row
    }
}

enum KeyboardMode: Equatable {
    case letters
    case symbols
    case symbolsAlt
    case numberPad(needsDecimal: Bool)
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
    case none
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
