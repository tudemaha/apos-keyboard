//
//  KeyboardLayoutTests.swift
//  keyboardTest
//
//  Created by Tude Maha on 31/12/2026.
//

import XCTest

final class KeyboardLayoutTests: XCTestCase {
    // MARK: Grid Width Invariants
    func testAllModesAlignToTenUnitGrid() {
        let modes: [KeyboardMode] = [
            .letters,
            .symbols,
            .symbolsAlt,
            .numberPad(needsDecimal: false),
            .numberPad(needsDecimal: true)
        ]
        let shifts: [ShiftState] = [.off, .on, .capsLock]
        
        for mode in modes {
            for shift in shifts {
                for needsGlobe in [false, true] {
                    let rows = KeyboardLayout.rows(
                        mode: mode,
                        shiftState: shift,
                        needsGlobe: needsGlobe
                    )
                    XCTAssertEqual(rows.count, 4, "Expected 4 rows for \(mode)")
                    
                    for (rowIndex, row) in rows.enumerated() {
                        let totalWidth = row.reduce(CGFloat(0)) {
                            $0 + $1.widthWeight
                        }
                        let expectedWidth: CGFloat = (
                            mode == .letters && rowIndex == 1 ? 9.0 : 10.0
                        )
                        XCTAssertEqual(
                            totalWidth,
                            expectedWidth,
                            accuracy: 0.0001,
                            "Row \(rowIndex) in \(mode) (needsGlobe: \(needsGlobe)) should sum to \(expectedWidth)"
                        )
                    }
                }
            }
        }
    }
    
    // MARK: Shift State
    func testPrimaryLettersRespectShiftState() {
        let lowerRows = KeyboardLayout.rows(mode: .letters, shiftState: .off, needsGlobe: false)
        let upperRows = KeyboardLayout.rows(mode: .letters, shiftState: .on, needsGlobe: false)
        let capsRows = KeyboardLayout.rows(mode: .letters, shiftState: .capsLock, needsGlobe: false)
        
        XCTAssertEqual(lowerRows[0][0].primaryLabel, "q")
        XCTAssertEqual(upperRows[0][0].primaryLabel, "Q")
        XCTAssertEqual(capsRows[0][0].primaryLabel, "Q")
        
        XCTAssertEqual(upperRows[0][0].hintLabel, "1")
        XCTAssertEqual(upperRows[0][0].longPressOptions, ["1"])
        
        XCTAssertEqual(lowerRows[0][2].longPressOptions.contains("é"), true)
        XCTAssertEqual(upperRows[0][2].longPressOptions.contains("É"), true)
    }
    
    // MARK: Globe Key
    func testGlobeKeyOnlyPresentWhenNeeded() {
        for mode in [KeyboardMode.letters, .symbols, .symbolsAlt] {
            let withoutGlobe = KeyboardLayout.rows(mode: mode, shiftState: .off, needsGlobe: false)
            let withGlobe = KeyboardLayout.rows(mode: mode, shiftState: .off, needsGlobe: true)
            
            XCTAssertTrue(withGlobe[3].contains { $0.action == .globe })
            XCTAssertFalse(withoutGlobe[3].contains { $0.action == .globe })
        }
    }
    
    // MARK: Mode Switching
    func testModeSwitchTargets() {
        let letters = KeyboardLayout.rows(mode: .letters, shiftState: .off, needsGlobe: false)
        let symbols = KeyboardLayout.rows(mode: .symbols, shiftState: .off, needsGlobe: false)
        let symbolsAlt = KeyboardLayout.rows(mode: .symbolsAlt, shiftState: .off, needsGlobe: false)

        XCTAssertEqual(letters[3][0].action, .modeSwitch(.symbols))
        XCTAssertEqual(symbols[2][0].action, .modeSwitch(.symbolsAlt))
        XCTAssertEqual(symbols[3][0].action, .modeSwitch(.letters))
        XCTAssertEqual(symbolsAlt[2][0].action, .modeSwitch(.symbols))
        XCTAssertEqual(symbolsAlt[3][0].action, .modeSwitch(.letters))
    }
    
    // MARK: Popup & Functional Keys
    func testFunctionalKeysDoNotShowPopup() {
        let letters = KeyboardLayout.rows(mode: .letters, shiftState: .off, needsGlobe: true)
        let noPopupActions: [KeyAction] = [.shift, .backspace, .space, .returnKey, .globe, .modeSwitch(.symbols)]

        for row in letters {
            for key in row where noPopupActions.contains(key.action) {
                XCTAssertFalse(key.showsPopup, "\(key.action) should not show a preview popup")
            }
        }
    }
    
    // MARK: Number Pad
    func testNumberPadLayoutAndBottomLeftKey() {
        let decimalRows = KeyboardLayout.rows(
            mode: .numberPad(needsDecimal: true),
            shiftState: .off,
            needsGlobe: true
        )
        XCTAssertEqual(decimalRows[0].map(\.primaryLabel), ["1", "2", "3"])
        XCTAssertEqual(decimalRows[1].map(\.primaryLabel), ["4", "5", "6"])
        XCTAssertEqual(decimalRows[2].map(\.primaryLabel), ["7", "8", "9"])
        XCTAssertEqual(decimalRows[3][0].action, .character("."))
        XCTAssertEqual(decimalRows[3][1].action, .character("0"))
        XCTAssertEqual(decimalRows[3][2].action, .backspace)
        
        let globeRows = KeyboardLayout.rows(
            mode: .numberPad(needsDecimal: false),
            shiftState: .off,
            needsGlobe: true
        )
        XCTAssertEqual(globeRows[3][0].action, .globe)
        
        let emptySlotRows = KeyboardLayout.rows(
            mode: .numberPad(needsDecimal: false),
            shiftState: .off,
            needsGlobe: false
        )
        XCTAssertEqual(emptySlotRows[3][0].action, .none)
    }
}
