//
//  KeyboardToolbarView.swift
//  keyboard
//
//  Created by Tude Maha on 31/12/2026.
//

import UIKit

@MainActor
final class KeyboardToolbarView: UIView {
    var onMoveCursorLeft: (() -> Void)?
    var onMoveCursorRight: (() -> Void)?
    var onDismiss: (() -> Void)?
    
    private let stackView = UIStackView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        setupViews()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews() {
        let leftButton = makeButton(
            systemName: "chevron.left",
            action: #selector(handleLeft)
        )
        let rightButton = makeButton(
            systemName: "chevron.right",
            action: #selector(handleRight)
        )
        let dismissButton = makeButton(
            systemName: "keyboard.chevron.compact.down",
            action: #selector(handleDismiss)
        )
        
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 0
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        let spacer = UIView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        
        stackView.addArrangedSubview(spacer)
        stackView.addArrangedSubview(leftButton)
        stackView.addArrangedSubview(rightButton)
        stackView.addArrangedSubview(dismissButton)
        
        addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.leadingAnchor
                .constraint(equalTo: leadingAnchor, constant: 8),
            stackView.trailingAnchor
                .constraint(equalTo: trailingAnchor, constant: -8),
            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
    
    private func makeButton(systemName: String, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 16, weight: .medium)
        button
            .setImage(
                UIImage(systemName: systemName, withConfiguration: config),
                for: .normal
            )
        button.tintColor = .secondaryLabel
        button.addTarget(self, action: action, for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(equalToConstant: 40),
            button.heightAnchor.constraint(equalToConstant: 36)
        ])
        return button
    }
    
    @objc private func handleLeft() {
        onMoveCursorLeft?()
    }
    
    @objc private func handleRight() {
        onMoveCursorRight?()
    }
    
    @objc private func handleDismiss() {
        onDismiss?()
    }
}
