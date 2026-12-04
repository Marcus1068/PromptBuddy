//
//  SettingsView.swift
//  PromptBuddy
//

import SwiftUI

/// The Settings window (⌘,).
struct SettingsView: View {
    var body: some View {
        TabView {
            Tab("Allgemein", systemImage: "gearshape") {
                GeneralSettingsView()
            }
            Tab("Darstellung", systemImage: "paintpalette") {
                AppearanceSettingsView()
            }
            Tab("Editor", systemImage: "character.cursor.ibeam") {
                EditorSettingsView()
            }
        }
        .frame(width: 620)
        .themedWindow()
    }
}

#Preview {
    SettingsView()
        .environment(ThemeStore())
        .environment(MenuBarSettings(setActivationPolicy: { _ in }))
}
