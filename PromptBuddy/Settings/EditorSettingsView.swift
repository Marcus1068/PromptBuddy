//
//  EditorSettingsView.swift
//  PromptBuddy
//

import SwiftUI

/// Settings tab for Markdown highlighting and the editor font.
struct EditorSettingsView: View {
    @Environment(ThemeStore.self) private var themeStore

    var body: some View {
        @Bindable var themeStore = themeStore

        Form {
            Section("Markdown") {
                Toggle("Syntax hervorheben", isOn: $themeStore.isHighlightingEnabled)
                Toggle("Festbreitenschrift verwenden", isOn: $themeStore.usesMonospacedFont)
            }

            Section {
                HighlightPreviewView(style: themeStore.highlightStyle)
            } header: {
                Text("Vorschau")
            } footer: {
                Text("Die Farben kommen aus dem Thema „\(themeStore.theme.displayName)“.")
                    .foregroundStyle(.secondary)
            }

            Section {
                Button("Darstellung zurücksetzen", systemImage: "arrow.counterclockwise") {
                    themeStore.reset()
                }
            }
        }
        .formStyle(.grouped)
    }
}

#Preview {
    EditorSettingsView()
        .environment(ThemeStore())
        .frame(width: 620, height: 520)
}
