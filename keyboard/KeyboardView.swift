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
    let toolbarView = KeyboardToolbarView()
    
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
    
    private var activeTouches: [UITouch: KeyButton] = [:]
    private var longPressTouch: UITouch?
    private var backspaceTouch: UITouch?
    private var lastShiftTapTime: TimeInterval = 0
    private var longPressTimer: Timer?
    private var backspaceDelayTimer: Timer?
    private var backspaceRepeatTimer: Timer?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isMultipleTouchEnabled = true
        
        addSubview(toolbarView)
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
        activeTouches.removeAll()
        popupView.hide()
        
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
    
    func setMode(_ newMode: KeyboardMode) {
        guard mode != newMode else { return }
        mode = newMode
        if mode != .letters {
            shiftState = .off
        }
        rebuildKeys()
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
                    isHighlighted: isKeyHighlighted(button)
                )
            }
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        let unit = bounds.width / KeyboardLayout.standardUnitsPerRow
        
        toolbarView.frame = CGRect(x: 0, y: 0, width: bounds.width, height: Self.topPadding)
        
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
        for touch in touches {
            let point = touch.location(in: self)
            guard let key = keyButton(at: point) else { continue }
            activateKey(key, for: touch)
        }
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let point = touch.location(in: self)
            
            if touch === longPressTouch, popupView.isShowingPicker {
                popupView.updateSelection(at: point)
                continue
            }
            
            guard let current = activeTouches[touch], current.definition.action != .backspace else {
                continue
            }
            
            if let newKey = keyButton(at: point), newKey !== current {
                deactivateKey(for: touch)
                activateKey(newKey, for: touch)
            }
        }
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            guard let key = activeTouches[touch] else { continue }
            
            let isPickerOwner = (touch === longPressTouch)
            let selectedOption = (isPickerOwner && popupView.isShowingPicker)
                ? popupView.selectedOption
                : nil
            
            deactivateKey(for: touch)
            
            if let selected = selectedOption {
                insertCharacterAndUpdateShift(selected)
            } else if key.definition.action != .backspace {
                performAction(key.definition.action)
            }
        }
    }
    
    override func touchesCancelled( _ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            deactivateKey(for: touch)
        }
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
    
    private func activateKey(_ key: KeyButton, for touch: UITouch) {
        if key.definition.action != .backspace {
            commitEarlierCharacterTouches(excluding: touch)
        }
        
        activeTouches[touch] = key
        key.setHighlighted(true)
        
        let definition = key.definition
        if definition.action == .backspace {
            backspaceTouch = touch
            onDeleteBackward?()
            startBackspaceRepeat()
            return
        }
        
        cancelLongPressTimer()
        longPressTouch = touch
        if definition.showsPopup {
            popupView
                .showPreview(
                    label: definition.primaryLabel,
                    anchorFrame: key.frame,
                    containerBounds: bounds
                )
        } else {
            popupView.hide()
        }
        
        if !definition.longPressOptions.isEmpty {
            startLongPressTimer(for: key, touch: touch)
        }
    }
    
    private func deactivateKey(for touch: UITouch) {
        guard let key = activeTouches.removeValue(forKey: touch) else { return }
        key.setHighlighted(isKeyHighlighted(key))
        
        if touch === longPressTouch {
            cancelLongPressTimer()
            longPressTouch = nil
            popupView.hide()
        }
        
        if touch === backspaceTouch {
            cancelBackspaceTimers()
            backspaceTouch = nil
        }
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
        case .backspace, .globe, .none:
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
    
    private func isKeyHighlighted(_ button: KeyButton) -> Bool {
        activeTouches.values.contains { $0 === button }
    }
    
    private func commitEarlierCharacterTouches(excluding newTouch: UITouch) {
        let earlierTouches = activeTouches.filter { existingTouch, existingKey in
            existingTouch !== newTouch
            && existingKey.definition.action != .backspace
            && existingKey.definition.action != .shift
            && !(existingTouch === longPressTouch && popupView.isShowingPicker)
        }
        
        for (existingTouch, existingKey) in earlierTouches {
            deactivateKey(for: existingTouch)
            performAction(existingKey.definition.action)
        }
    }
    
    // MARK: Timers
    private func startLongPressTimer(for key: KeyButton, touch: UITouch) {
        longPressTimer?.invalidate()
        longPressTimer = Timer
            .scheduledTimer(withTimeInterval: 0.35, repeats: false) { [weak self, weak key, weak touch] _ in
                MainActor.assumeIsolated {
                    guard let self, let key, let touch,
                            self.longPressTouch === touch,
                            self.activeTouches[touch] === key else { return }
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
        cancelBackspaceTimers()
        
        backspaceDelayTimer = Timer
            .scheduledTimer(withTimeInterval: 0.4, repeats: false) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self, let touch = self.backspaceTouch,
                            self.activeTouches[touch]?.definition.action == .backspace else { return }
                    self.backspaceRepeatTimer = Timer
                        .scheduledTimer(withTimeInterval: 0.08, repeats: true) { [weak self] _ in
                            MainActor.assumeIsolated {
                                self?.onDeleteBackward?()
                            }
                        }
                }
            }
    }
    
    private func cancelLongPressTimer() {
        longPressTimer?.invalidate()
        longPressTimer = nil
    }
    
    private func cancelBackspaceTimers() {
        backspaceDelayTimer?.invalidate()
        backspaceDelayTimer = nil
        backspaceRepeatTimer?.invalidate()
        backspaceRepeatTimer = nil
    }
    
    private func cancelTimers() {
        cancelLongPressTimer()
        cancelBackspaceTimers()
    }
    
    func setAutoShift(_ shouldShift: Bool) {
        guard mode == .letters, shiftState != .capsLock else { return }
        let target: ShiftState = shouldShift ? .on : .off
        guard shiftState != target else { return }
        shiftState = target
        refreshKeyAppearances()
    }
}
