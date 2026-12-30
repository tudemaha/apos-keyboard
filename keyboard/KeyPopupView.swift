//
//  KeyPopupView.swift
//  keyboard
//
//  Created by Tude Maha on 29/12/2026.
//

import UIKit

@MainActor
final class KeyPopupView: UIView {
    private enum Mode {
        case hidden
        case preview
        case picker([String])
    }
    
    private var mode: Mode = .hidden
    private let previewLabel = UILabel()
    private var optionLabels: [UILabel] = []
    private var optionFrames: [CGRect] = []
    private var selectedIndex: Int = 0
    
    private let optionWidth: CGFloat = 34
    private let pickerHeight: CGFloat = 44
    private let previewHeight: CGFloat = 46
    
    var isShowingPicker: Bool {
        if case .picker = mode { return true }
        return false
    }
    
    var selectedOption: String? {
        guard case .picker(let options) = mode,
              options.indices.contains(selectedIndex) else {
            return nil
        }
        return options[selectedIndex]
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        isHidden = true
        isUserInteractionEnabled = false
        
        backgroundColor = .systemBackground
        layer.cornerRadius = 8
        layer.cornerCurve = .continuous
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.25
        layer.shadowRadius = 6
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.borderWidth = 0.5
        layer.borderColor = UIColor.separator.cgColor
        
        previewLabel.font = .systemFont(ofSize: 28, weight: .regular)
        previewLabel.textColor = .label
        previewLabel.textAlignment = .center
        addSubview(previewLabel)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func showPreview(label: String, anchorFrame: CGRect, containerBounds: CGRect) {
        clearOptionLabels()
        mode = .preview
        
        let width = max(anchorFrame.width + 10, 40)
        let height = previewHeight
        
        let margin: CGFloat = 4
        var x = anchorFrame.midX - (width / 2)
        x = min(max(x, containerBounds.minX + margin), containerBounds.maxX - width - margin)
        let y = max(anchorFrame.minY - height + 4, containerBounds.minY + 2)
        
        frame = CGRect(x: x, y: y, width: width, height: height)
        previewLabel.frame = bounds
        previewLabel.text = label
        previewLabel.isHidden = false
        isHidden = false
    }
    
    func showOptions(_ options: [String], anchorFrame: CGRect, containerBounds: CGRect) {
        guard !options.isEmpty else { return }
        clearOptionLabels()
        previewLabel.isHidden = true
        mode = .picker(options)
        
        let margin: CGFloat = 4
        let horizontalPadding: CGFloat = 6
        let maxAvailableWidth = max(containerBounds.width - (margin * 2), optionWidth)
        let rawWidth = (CGFloat(options.count) * optionWidth) + (horizontalPadding * 2)
        let totalWidth = min(rawWidth, maxAvailableWidth)
        let cellWidth = (totalWidth - (horizontalPadding * 2)) / CGFloat(options.count)
        
        var x = anchorFrame.midX - (totalWidth / 2)
        x = min(max(x, containerBounds.minX + margin), containerBounds.maxX - totalWidth - margin)
        let y = max(anchorFrame.minY - pickerHeight + 4, containerBounds.minY + 2)
        
        frame = CGRect(x: x, y: y, width: totalWidth, height: pickerHeight)
        
        let localAnchorX = anchorFrame.midX - frame.minX
        var bestIndex = 0
        var bestDistance = CGFloat.greatestFiniteMagnitude
        
        for (index, option) in options.enumerated() {
            let cellFrame = CGRect(
                x: horizontalPadding + (CGFloat(index) * cellWidth),
                y: 4,
                width: cellWidth,
                height: pickerHeight - 8
            )
            optionFrames.append(cellFrame)
            
            let label = UILabel(frame: cellFrame)
            label.text = option
            label.font = .systemFont(ofSize: 22, weight: .regular)
            label.textAlignment = .center
            label.layer.cornerRadius = 6
            label.layer.cornerCurve = .continuous
            label.clipsToBounds = true
            addSubview(label)
            optionLabels.append(label)
            
            let distance = abs(cellFrame.midX - localAnchorX)
            if distance < bestDistance {
                bestDistance = distance
                bestIndex = index
            }
        }
        
        selectedIndex = bestIndex
        updateOptionHighlights()
        isHidden = false
    }
    
    func updateSelection(at pointInContainer: CGPoint) {
        guard case .picker(let options) = mode, !options.isEmpty else { return }
        let localX = pointInContainer.x - frame.minX
        
        var closestIndex = selectedIndex
        var closestDistance = CGFloat.greatestFiniteMagnitude
        for (index, cellFrame) in optionFrames.enumerated() {
            let distance = abs(cellFrame.midX - localX)
            if distance < closestDistance {
                closestDistance = distance
                closestIndex = index
            }
        }
        
        guard closestIndex != selectedIndex else { return }
        selectedIndex = closestIndex
        updateOptionHighlights()
    }
    
    func hide() {
        mode = .hidden
        isHidden = true
        previewLabel.isHidden = true
        clearOptionLabels()
    }
    
    private func updateOptionHighlights() {
        for (index, label) in optionLabels.enumerated() {
            label.backgroundColor = (index == selectedIndex) ? .systemBlue : .clear
            label.textColor = (index == selectedIndex) ? .white : .label
        }
    }
    
    private func clearOptionLabels() {
        for label in optionLabels {
            label.removeFromSuperview()
        }
        optionLabels.removeAll(keepingCapacity: true)
        optionFrames.removeAll(keepingCapacity: true)
    }
}
