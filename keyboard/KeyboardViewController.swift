//
//  KeyboardViewController.swift
//  keyboard
//
//  Created by Tude Maha on 28/12/2026.
//

import UIKit
import SwiftUI
import Combine

final class KeyboardState: ObservableObject {
    @Published var needsGlobe = false
}

class KeyboardViewController: UIInputViewController {
    private let state = KeyboardState()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let host = UIHostingController(
            rootView: KeyboardView(state: state, controller: self)
        )
        addChild(host)
        view.addSubview(host.view)
        host.view.backgroundColor = .clear
        host.view.translatesAutoresizingMaskIntoConstraints = false
        
        let height = host.view.heightAnchor.constraint(equalToConstant: 216)
        height.priority = UILayoutPriority(999)
        NSLayoutConstraint.activate([
            host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            host.view.topAnchor.constraint(equalTo: view.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            height
        ])
        host.didMove(toParent: self)
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        if state.needsGlobe != needsInputModeSwitchKey {
            state.needsGlobe = needsInputModeSwitchKey
        }
    }
}

struct KeyboardView: View {
    @ObservedObject var state: KeyboardState
    unowned let controller: UIInputViewController
    
    @State private var shifted = false
    @State private var symbols = false
    
    private var rows: [String] {
        symbols ? ["1234567890", "@#$_&-+()/", "*\"':;!?"]
        : ["qwertyuiop", "asdfghjkl", "zxcvbnm"]
    }
    
    var body: some View {
        GeometryReader{ geo in
            let unit = geo.size.width / 10
            
            VStack(spacing: 0) {
                row(rows[0], unit)
                row(rows[1], unit)
                
                HStack(spacing: 0) {
                    Key(
                        label: symbols ? "=\\<" : (shifted ? "⬆" : "⇧"),
                        width: unit * 1.5) {
                            if !symbols { shifted.toggle() }
                        }
                    row(rows[2], unit)
                    Key(label: "⌫", width: unit * 1.5) {
                        controller.textDocumentProxy.deleteBackward()
                    }
                }
                
                HStack(spacing: 0) {
                    Key(label: symbols ? "ABC" : "123", width: unit * 1.5) { symbols.toggle() }
                    if state.needsGlobe {
                        GlobeKey(controller: controller).frame(width: unit, height: 54)
                    }
                    Key(label: ",", width: unit) { type(",") }
                    Key(label: "space", width: unit * (state.needsGlobe ? 4 : 5)) { type(" ") }
                    Key(label: ".", width: unit) { type(".") }
                    Key(label: "⏎", width: unit * 1.5) { type("\n") }
                }
            }
        }
        .frame(height: 216)
    }
    
    private func row(_ chars: String, _ unit: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(chars.map(String.init), id: \.self) { c in
                let text = shifted && !symbols ? c.uppercased() : c
                Key(label: text, width: unit) { type(text) }
            }
        }
    }
    
    private func type(_ text: String) {
        controller.textDocumentProxy.insertText(text)
        shifted = false
    }
}

struct Key: View {
    let label: String
    let width: CGFloat
    let action: () -> Void
    @GestureState private var pressed = false
    
    var body: some View {
        Text(label)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(RoundedRectangle(cornerRadius: 6)
                .fill(Color(pressed ? .systemGray3 : .systemBackground))
            )
            .padding(.horizontal, 3)
            .padding(.vertical, 5)
            .frame(width: width, height: 54)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .updating($pressed) { _, state, _ in state = true }
                .onEnded { _ in action() }
            )
    }
}

struct GlobeKey: UIViewRepresentable {
    unowned let controller: UIInputViewController
    
    func makeUIView(context: Context) -> some UIView {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "globe"), for: .normal)
        button
            .addTarget(
                controller,
                action: #selector(
                    UIInputViewController.handleInputModeList(from:with:)
                ),
                for: .allTouchEvents
            )
        return button
    }
    
    func updateUIView(_ uiView: UIViewType, context: Context) { }
}
