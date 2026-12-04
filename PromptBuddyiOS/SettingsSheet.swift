//
//  SettingsSheet.swift
//  PromptBuddyiOS
//

import SwiftUI

/// The settings, which are a separate window on the Mac, as a sheet.
struct SettingsSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            TabView {
                Tab("Darstellung", systemImage: "paintpalette") {
                    AppearanceSettingsView()
                }
                Tab("Editor", systemImage: "character.cursor.ibeam") {
                    EditorSettingsView()
                }
            }
            .navigationTitle("Einstellungen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") {
                        dismiss()
                    }
                }
            }
        }
        .themedWindow()
    }
}

#Preview {
    SettingsSheet()
        .environment(ThemeStore())
}
