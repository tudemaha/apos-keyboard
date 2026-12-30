//
//  KeyboardView.swift
//  keyboard
//
//  Created by Tude Maha on 30/12/2026.
//

import UIKit

@MainActor
final class KeyboardView: UIView {
    static let topPadding: CGFloat = 46
    static let rowHeight: CGFloat = 54
    static let preferredHeight: CGFloat = topPadding + (rowHeight * 4)
    
    var onInsertText: ((String) -> Void)?
    var onDeleteBackward: (() -> Void)?
    
    let globeButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(
            pointSize: 18,
            weight: .regular
        )
        button.setImage(
                UIImage(systemName: "globe", withConfiguration: config),
                for: .normal
            )
        button.tintColor = .label
        button.backgroundColor = .secondarySystemFill
        button.layer.cornerRadius = 6
        button.layer.cornerCurve = .continuous
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.22
        button.layer.shadowRadius = 0
        button.layer.shadowOffset = CGSize(width: 0, height: 1)
        button.isHidden = true
        return button
    }()
    
    private(set) var mode: KeyboardMode = .letters
    private(set) var shiftState: ShiftState = .off
    var needsGlobe: Bool = false {
        didSet {
            guard oldValue != needsGlobe else { return }
            rebuildKeys()
        }
    }
    var returnKeyType: UIReturnKeyType = .default {
        didSet {
            guard oldValue != returnKeyType else { return }
            refreshKeyAppearances()
        }
    }
    
    private var rowDefinitions: [[KeyDefinition]] = []
    private var rowButtons: [[KeyButton]] = []
    private let popupView = KeyPopupView()
    
    private var activeKey: KeyButton?
    private var lastShiftTapTime: TimeInterval = 0
    private var longPressTimer: Timer?
    private var backspaceDelayTimer: Timer?
    private var backspaceRepeatTimer: Timer?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .secondarySystemBackground
        isMultipleTouchEnabled = false
        
        addSubview(globeButton)
        addSubview(popupView)
        rebuildKeys()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    deinit {
        longPressTimer?.invalidate()
        backspaceDelayTimer?.invalidate()
        backspaceRepeatTimer?.invalidate()
    }
    
    // MARK: Key creation & layout
    private func rebuildKeys() {
        // Remove old key buttons
        for row in rowButtons {
            for button in row {
                button.removeFromSuperview()
            }
        }
        rowButtons.removeAll()
        
        rowDefinitions = KeyboardLayout.rows(
            mode: mode,
            shiftState: shiftState,
            needsGlobe: needsGlobe
        )
        
        globeButton.isHidden = !needsGlobe
        
        for row in rowDefinitions {
            var buttonsInRow: [KeyButton] = []
            for definition in row {
                let button = KeyButton(definition: definition)
                button
                    .update(
                        definition: definition,
                        shiftState: shiftState,
                        returnKeyType: returnKeyType,
                        isHighlighted: false
                    )
                if definition.action == .globe {
                    button.isHidden = true
                }
                addSubview(button)
                buttonsInRow.append(button)
            }
            rowButtons.append(buttonsInRow)
        }
        
        // Always keep popupView on top of every key
        bringSubviewToFront(popupView)
        setNeedsLayout()
    }
    
    private func refreshKeyAppearances() {
        rowDefinitions = KeyboardLayout.rows(
            mode: mode,
            shiftState: shiftState,
            needsGlobe: needsGlobe
        )
        for (rowIndex, row) in rowButtons.enumerated() where rowDefinitions.indices.contains(rowIndex) {
            for (colIndex, button) in row.enumerated() where rowDefinitions[rowIndex].indices.contains(colIndex) {
                button.update(
                    definition: rowDefinitions[rowIndex][colIndex],
                    shiftState: shiftState,
                    returnKeyType: returnKeyType,
                    isHighlighted: button === activeKey
                )
            }
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        let unit = bounds.width / KeyboardLayout.standardUnitsPerRow
        
        for (rowIndex, buttons) in rowButtons.enumerated() {
            let totalWeight = buttons.reduce(CGFloat(0)) {
                $0 + $1.definition.widthWeight
            }
            let rowWidth = totalWeight * unit
            var x = (bounds.width - rowWidth) / 2
            let y = Self.topPadding + (CGFloat(rowIndex) * Self.rowHeight)
            
            for button in buttons {
                let width = button.definition.widthWeight * unit
                let keyFrame = CGRect(
                    x: x,
                    y: y,
                    width: width,
                    height: Self.rowHeight
                )
                button.frame = keyFrame
                
                if button.definition.action == .globe {
                    globeButton.frame = keyFrame.insetBy(dx: 3, dy: 4.5)
                }
                
                x += width
            }
        }
    }
    
    // MARK: Touch handling
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let point = touches.first?.location(in: self),
              let key = keyButton(at: point) else {
            return
        }
        activateKey(key)
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let point = touches.first?.location(in: self) else { return }
        
        if popupView.isShowingPicker {
            popupView.updateSelection(at: point)
            return
        }
        
        guard let current = activeKey, current.definition.action != .backspace else { return }
        if let newKey = keyButton(at: point), newKey !== current {
            deactivateCurrentKey()
            activateKey(newKey)
        }
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        defer {
            cancelTimers()
            activeKey?.setHighlighted(false)
            activeKey = nil
            popupView.hide()
        }
        
        guard let key = activeKey else { return }
        
        if popupView.isShowingPicker, let selected = popupView.selectedOption {
            insertCharacterAndUpdateShift(selected)
            return
        }
        
        if key.definition.action == .backspace {
            return
        }
        
        performAction(key.definition.action)
    }
    
    override func touchesCancelled( _ touches: Set<UITouch>, with event: UIEvent?
    ) {
        cancelTimers()
        activeKey?.setHighlighted(false)
        activeKey = nil
        popupView.hide()
    }
    
    // MARK: Key activation & action
    private func keyButton(at point: CGPoint) -> KeyButton? {
        for row in rowButtons {
            for button in row where !button.isHidden {
                if button.frame.contains(point) {
                    return button
                }
            }
        }
        
        return nil
    }
    
    private func activateKey(_ key: KeyButton) {
        activeKey = key
        key.setHighlighted(true)
        
        let definition = key.definition
        if definition.action == .backspace {
            onDeleteBackward?()
            startBackspaceRepeat()
            return
        }
        
        if definition.showsPopup {
            popupView
                .showPreview(
                    label: definition.primaryLabel,
                    anchorFrame: key.frame,
                    containerBounds: bounds
                )
        }
        
        if !definition.longPressOptions.isEmpty {
            startLongPressTimer(for: key)
        }
    }
    
    private func deactivateCurrentKey() {
        cancelTimers()
        activeKey?.setHighlighted(false)
        activeKey = nil
        popupView.hide()
    }
    
    private func performAction(_ action: KeyAction) {
        switch action {
        case .character(let text):
            insertCharacterAndUpdateShift(text)
        case .space:
            onInsertText?(" ")
        case .returnKey:
            onInsertText?("\n")
        case .shift:
            handleShiftTap()
        case .modeSwitch(let newMode):
            mode = newMode
            if mode != .letters {
                shiftState = .off
            }
            rebuildKeys()
        case .backspace, .globe:
            break
        }
    }
    
    private func insertCharacterAndUpdateShift(_ text: String) {
        onInsertText?(text)
        if shiftState == .on {
            shiftState = .off
            refreshKeyAppearances()
        }
    }
    
    private func handleShiftTap() {
        let now = CACurrentMediaTime()
        let isDoubleTap = (now - lastShiftTapTime) < 0.3
        lastShiftTapTime = now
        
        switch shiftState {
        case .off:
            shiftState = .on
        case .on:
            shiftState = isDoubleTap ? .capsLock : .off
        case .capsLock:
            shiftState = .off
        }
        
        refreshKeyAppearances()
    }
    
    // MARK: Timers
    private func startLongPressTimer(for key: KeyButton) {
        longPressTimer?.invalidate()
        longPressTimer = Timer
            .scheduledTimer(withTimeInterval: 0.35, repeats: false) { [weak self, weak key] _ in
                MainActor.assumeIsolated {
                    guard let self, let key, self.activeKey === key else { return }
                    self.popupView
                        .showOptions(
                            key.definition.longPressOptions,
                            anchorFrame: key.frame,
                            containerBounds: self.bounds
                        )
                }
            }
    }
    
    private func startBackspaceRepeat() {
        backspaceDelayTimer?.invalidate()
        backspaceRepeatTimer?.invalidate()
        
        backspaceDelayTimer = Timer
            .scheduledTimer(withTimeInterval: 0.4, repeats: false) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self, self.activeKey?.definition.action == .backspace else { return }
                    self.backspaceRepeatTimer = Timer
                        .scheduledTimer(withTimeInterval: 0.08, repeats: true) { [weak self] _ in
                            MainActor.assumeIsolated {
                                self?.onDeleteBackward?()
                            }
                        }
                }
            }
    }
    
    private func cancelTimers() {
        longPressTimer?.invalidate()
        longPressTimer = nil
        backspaceDelayTimer?.invalidate()
        backspaceDelayTimer = nil
        backspaceRepeatTimer?.invalidate()
        backspaceRepeatTimer = nil
    }
    
    func setAutoShift(_ shouldShift: Bool) {
        guard mode == .letters, shiftState != .capsLock else { return }
        let target: ShiftState = shouldShift ? .on : .off
        guard shiftState != target else { return }
        shiftState = target
        refreshKeyAppearances()
    }
}
