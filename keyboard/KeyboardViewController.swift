//
//  KeyboardViewController.swift
//  keyboard
//
//  Created by Tude Maha on 28/12/2026.
//

import UIKit

class KeyboardViewController: UIInputViewController {
    private let keyboardView = KeyboardView()
    private var lastKeyboardType: UIKeyboardType?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        keyboardView.translatesAutoresizingMaskIntoConstraints = false
        keyboardView.onInsertText = { [weak self] text in
            self?.textDocumentProxy.insertText(text)
            self?.updateAutoCapitalization()
        }
        keyboardView.onDeleteBackward = { [weak self] in
            self?.textDocumentProxy.deleteBackward()
            self?.updateAutoCapitalization()
        }
        keyboardView.globeButton
            .addTarget(
                self,
                action: #selector(handleInputModeList(from:with:)),
                for: .allTouchEvents
            )
        keyboardView.toolbarView.onMoveCursorLeft = { [weak self] in
            self?.textDocumentProxy.adjustTextPosition(byCharacterOffset: -1)
        }
        keyboardView.toolbarView.onMoveCursorRight = { [weak self] in
            self?.textDocumentProxy.adjustTextPosition(byCharacterOffset: 1)
        }
        keyboardView.toolbarView.onDismiss = { [weak self] in
            self?.dismissKeyboard()
        }
        
        view.addSubview(keyboardView)
        
        let height = keyboardView.heightAnchor.constraint(
            equalToConstant: KeyboardView.preferredHeight
        )
        height.priority = UILayoutPriority(999)
        
        NSLayoutConstraint.activate([
            keyboardView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            keyboardView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            keyboardView.topAnchor.constraint(equalTo: view.topAnchor),
            keyboardView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            height
        ])
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        keyboardView.needsGlobe = needsInputModeSwitchKey
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateReturnKeyType()
        updateKeyboardType()
        updateAutoCapitalization()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        view.window?.gestureRecognizers?.forEach { recognizer in
            recognizer.delaysTouchesBegan = false
        }
    }
    
    override func textDidChange(_ textInput: (any UITextInput)?) {
        super.textDidChange(textInput)
        updateReturnKeyType()
        updateKeyboardType()
        updateAutoCapitalization()
    }
    
    private func updateReturnKeyType() {
        keyboardView.returnKeyType = textDocumentProxy.returnKeyType ?? .default
    }
    
    private func shouldAutoCapitalize() -> Bool {
        let type = textDocumentProxy.autocapitalizationType ?? .sentences
        let before = textDocumentProxy.documentContextBeforeInput ?? ""
        
        switch type {
        case .none:
            return false
        case .allCharacters:
            return true
        case .words:
            return before.isEmpty || before.last?.isWhitespace == true
        case .sentences:
            if before.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return true
            }
            if before.hasSuffix("\n") {
                return true
            }
            if before.last?.isWhitespace == true {
                let trimmed = before.trimmingCharacters(in: .whitespaces)
                if let last = trimmed.last, ".!?".contains(last) {
                    return true
                }
            }
            return false
        @unknown default:
            return false
        }
    }
    
    private func updateAutoCapitalization() {
        keyboardView.setAutoShift(shouldAutoCapitalize())
    }
    
    private func updateKeyboardType() {
        let type = textDocumentProxy.keyboardType ?? .default
        let needsDecimal = (type == .decimalPad)
        guard type != lastKeyboardType else { return }
        lastKeyboardType = type
        
        switch type {
        case .numberPad, .asciiCapableNumberPad, .phonePad, .decimalPad:
            keyboardView.setMode(.numberPad(needsDecimal: needsDecimal))
        case .numbersAndPunctuation:
            keyboardView.setMode(.symbols)
        default:
            keyboardView.setMode(.letters)
        }
    }
}
