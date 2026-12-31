//
//  KeyButton.swift
//  keyboard
//
//  Created by Tude Maha on 29/12/2026.
//

import UIKit

@MainActor
final class KeyButton: UIView {
    private let keycapView = UIView()
    private let titleLabel = UILabel()
    private let hintLabel = UILabel()
    private let iconView = UIImageView()
    
    private(set) var definition: KeyDefinition
    private var shiftState: ShiftState = .off
    private var isKeyHighlighted = false
    private var returnKeyType: UIReturnKeyType = .default
    
    init(definition: KeyDefinition) {
        self.definition = definition
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        
        setupViews()
        applyAppearance()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews() {
        keycapView.layer.cornerRadius = 6
        keycapView.layer.cornerCurve = .continuous
        keycapView.layer.shadowColor = UIColor.black.cgColor
        keycapView.layer.shadowOpacity = 0.22
        keycapView.layer.shadowRadius = 0
        keycapView.layer.shadowOffset = CGSize(width: 0, height: 1)
        addSubview(keycapView)
        
        titleLabel.textAlignment = .center
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.7
        keycapView.addSubview(titleLabel)
        
        hintLabel.font = .systemFont(ofSize: 9, weight: .medium)
        hintLabel.textColor = .secondaryLabel
        hintLabel.textAlignment = .right
        keycapView.addSubview(hintLabel)
        
        iconView.contentMode = .scaleAspectFit
        keycapView.addSubview(iconView)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        keycapView.frame = bounds.insetBy(dx: 3, dy: 4.5)
        
        let inner = keycapView.bounds
        titleLabel.frame = inner
        iconView.frame = inner.insetBy(dx: 8, dy: 11)
        
        if !hintLabel.isHidden {
            hintLabel.frame = CGRect(
                x: inner.width - 14,
                y: 2,
                width: 11,
                height: 11
            )
        }
    }
    
    func update(
        definition: KeyDefinition,
        shiftState: ShiftState,
        returnKeyType: UIReturnKeyType = .default,
        isHighlighted: Bool
    ) {
        self.definition = definition
        self.shiftState = shiftState
        self.returnKeyType = returnKeyType
        self.isKeyHighlighted = isHighlighted
        applyAppearance()
        setNeedsLayout()
    }
    
    func setHighlighted(_ highlighted: Bool) {
        guard isKeyHighlighted != highlighted else { return }
        isKeyHighlighted = highlighted
        applyColors()
    }
    
    private func applyAppearance() {
        keycapView.isHidden = (definition.action == .none)
        
        switch definition.action {
        case .shift:
            titleLabel.isHidden = true
            hintLabel.isHidden = true
            iconView.isHidden = false
            let name = shiftState == .off ? "shift"
                : shiftState == .on ? "shift.fill"
                : "capslock.fill"
            iconView.image = UIImage(systemName: name)
        
        case .backspace:
            titleLabel.isHidden = true
            hintLabel.isHidden = true
            iconView.isHidden = false
            iconView.image = UIImage(systemName: "delete.left")
            
        case .returnKey:
            titleLabel.isHidden = true
            hintLabel.isHidden = true
            iconView.isHidden = false
            iconView.image = UIImage(
                systemName: returnKeySymbolName(for: returnKeyType)
            )
            
        case .modeSwitch:
            titleLabel.isHidden = false
            hintLabel.isHidden = true
            iconView.isHidden = true
            titleLabel.font = .systemFont(ofSize: 15, weight: .medium)
            titleLabel.text = definition.primaryLabel
            
        case .character:
            titleLabel.isHidden = false
            iconView.isHidden = true
            titleLabel.font = .systemFont(ofSize: definition.style == .functional ? 20 : 22)
            titleLabel.text = definition.primaryLabel
            hintLabel.isHidden = (definition.hintLabel == nil)
            hintLabel.text = definition.hintLabel
            
        case .space, .globe, .none:
            titleLabel.isHidden = true
            hintLabel.isHidden = true
            iconView.isHidden = true
        }
        
        applyColors()
    }
    
    private func applyColors() {
        let isShiftActive = definition.action == .shift && shiftState != .off
        
        switch definition.style {
        case .character:
            keycapView.backgroundColor = isKeyHighlighted ? .systemGray3 : .systemBackground
            titleLabel.textColor = .label
            iconView.tintColor = .label
            
        case .functional:
            if isShiftActive {
                keycapView.backgroundColor = isKeyHighlighted ? .systemGray3 : .systemBackground
            } else {
                keycapView.backgroundColor = isKeyHighlighted ? .systemBackground : .secondarySystemFill
            }
            titleLabel.textColor = .label
            iconView.tintColor = .label
            
        case .primaryAction:
            keycapView.backgroundColor = isKeyHighlighted
                ? UIColor.systemBlue.withAlphaComponent(0.75)
                : .systemBlue
            titleLabel.textColor = .white
            iconView.tintColor = .white
        }
    }
    
    private func returnKeySymbolName(for type: UIReturnKeyType) -> String {
        switch type {
        case .search, .google, .yahoo:
            return "magnifyingglass"
        case .go, .route, .join:
            return "arrow.right"
        case .send:
            return "paperplane.fill"
        case .next:
            return "arrow.right.to.line"
        case .done:
            return "checkmark"
        case .default, .continue, .emergencyCall:
            return "return"
        @unknown default:
            return "return"
        }
    }
}
