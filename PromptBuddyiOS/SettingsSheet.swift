//
//  SettingsSheet.swift
//  PromptBuddyiOS
//
//  Copyright (C) 2026 Marcus Deuß
//  SPDX-License-Identifier: GPL-3.0-or-later
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.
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
                Tab("Drucken", systemImage: "printer") {
                    PrintSettingsView()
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
