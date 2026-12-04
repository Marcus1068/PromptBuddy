//
//  AppearanceSettingsView.swift
//  PromptBuddy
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
