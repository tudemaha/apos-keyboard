//
//  KeyboardViewController.swift
//  keyboard
//
//  Created by Tude Maha on 28/12/2026.
//

import UIKit

class KeyboardViewController: UIInputViewController {
    private let keyboardView = KeyboardView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        keyboardView.translatesAutoresizingMaskIntoConstraints = false
        keyboardView.onInsertText = { [weak self] text in
            self?.textDocumentProxy.insertText(text)
        }
        keyboardView.onDeleteBackward = { [weak self] in
            self?.textDocumentProxy.deleteBackward()
        }
        keyboardView.globeButton
            .addTarget(
                self,
                action: #selector(handleInputModeList(from:with:)),
                for: .allTouchEvents
            )
        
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
    }
    
    override func textDidChange(_ textInput: (any UITextInput)?) {
        super.textDidChange(textInput)
        updateReturnKeyType()
    }
    
    private func updateReturnKeyType() {
        keyboardView.returnKeyType = textDocumentProxy.returnKeyType ?? .default
    }
}
