//
//  ContentView.swift
//  apos
//
//  Created by Tude Maha on 28/12/2026.
//

import SwiftUI

struct ContentView: View {
    @Environment(\.openURL) private var openURL
    
    @State private var notesText = ""
    @State private var searchText = ""
    @State private var sendText = ""
    @State private var goText = ""
    @State private var doneText = ""
    @State private var nextText  = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Label("Tap Open Settings below", systemImage: "1.circle.fill")
                    Label("Open Keyboards and enable APOS", systemImage: "2.circle.fill")
                    Label("Tap the globe key (🌐) when typing", systemImage: "3.circle.fill")
                    
                    Button {
                        if let url = URL(
                            string: UIApplication.openSettingsURLString
                        ) {
                            openURL(url)
                        }
                    } label: {
                        Label("Open Settings", systemImage: "gear")
                    }
                } header: {
                    Text("Setup")
                }
                
                Section {
                    TextEditor(text: $notesText)
                        .frame(minHeight: 110)
                        .overlay(alignment: .topLeading) {
                            if notesText.isEmpty {
                                Text("Try typing, Shift, Caps Lock, ?123, and long-press...")
                                    .foregroundStyle(.tertiary)
                                    .padding(.top, 8)
                                    .padding(.leading, 4)
                                    .allowsHitTesting(false)
                            }
                        }
                    
                    if !notesText.isEmpty {
                        Button("Clear", role: .destructive) {
                            notesText = ""
                        }
                    }
                } header: {
                    Text("Playground")
                }
                
                Section {
                    TextField("Search", text: $searchText)
                        .submitLabel(.search)
                    TextField("Send", text: $sendText)
                        .submitLabel(.send)
                    TextField("Go", text: $goText)
                        .submitLabel(.go)
                    TextField("Done", text: $doneText)
                        .submitLabel(.done)
                    TextField("Next", text: $nextText)
                        .submitLabel(.next)
                } header: {
                    Text("Return Key Test")
                } footer: {
                    Text("APOS runs offline with Full Access disabled. No network calls or data collections.")
                }
            }
            .navigationTitle("APOS Keyboard")
        }
    }
}

#Preview {
    ContentView()
}
