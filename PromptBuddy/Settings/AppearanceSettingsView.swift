//
//  AppearanceSettingsView.swift
//  PromptBuddy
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

/// Settings tab for the color theme, light or dark mode and the window background.
struct AppearanceSettingsView: View {
    @Environment(ThemeStore.self) private var themeStore

    var body: some View {
        @Bindable var themeStore = themeStore

        Form {
            Section {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), alignment: .top)]) {
                    ForEach(AppTheme.allCases) { theme in
                        ThemeCard(theme: theme, isSelected: themeStore.theme == theme) {
                            themeStore.theme = theme
                        }
                    }
                }
            } header: {
                Text("Farbthema")
            } footer: {
                Text("Das Thema färbt Akzente, Fensterhintergrund und die Markdown-Hervorhebung.")
                    .foregroundStyle(.secondary)
            }

            Section("Fenster") {
                Picker("Erscheinungsbild", selection: $themeStore.appearance) {
                    ForEach(AppearanceMode.allCases) { mode in
                        Label(mode.displayName, systemImage: mode.systemImage).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .iOSTitleAbove("Erscheinungsbild")

                Picker("Farbiger Hintergrund", selection: $themeStore.backgroundIntensity) {
                    ForEach(BackgroundIntensity.allCases) { intensity in
                        Text(intensity.displayName).tag(intensity)
                    }
                }
                .pickerStyle(.segmented)
                .iOSTitleAbove("Farbiger Hintergrund")
            }
        }
        .formStyle(.grouped)
        .themedBackground()
    }
}

#Preview {
    AppearanceSettingsView()
        .environment(ThemeStore())
        .frame(width: 620, height: 640)
}
