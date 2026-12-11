//
//  EditorSettingsView.swift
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

/// Settings tab for Markdown highlighting and the editor font.
struct EditorSettingsView: View {
    @Environment(ThemeStore.self) private var themeStore
    @AppStorage(AssistantSettings.suggestsMetadataOnImportKey) private var suggestsMetadataOnImport = false
    private let isAssistantAvailable = OnDevicePromptAssistant().isAvailable

    var body: some View {
        @Bindable var themeStore = themeStore

        Form {
            Section("Markdown") {
                Toggle("Syntax hervorheben", isOn: $themeStore.isHighlightingEnabled)
                Toggle("Festbreitenschrift verwenden", isOn: $themeStore.usesMonospacedFont)
            }

            Section {
                Toggle("<Name> als Platzhalter erkennen", isOn: $themeStore.recognizesAngleBracketPlaceholders)
            } header: {
                Text("Platzhalter")
            } footer: {
                Text("""
                    Neben {{Name}} gilt dann auch <Name> als Platzhalter. XML-Abschnitte mit schließendem Tag \
                    wie <rules>…</rules>, HTML-Tags und Code bleiben unverändert.
                    """)
                    .foregroundStyle(.secondary)
            }

            Section {
                Toggle("Titel und Tags beim Import vorschlagen", isOn: $suggestsMetadataOnImport)
                    .disabled(!isAssistantAvailable)
            } header: {
                Text("Apple Intelligence")
            } footer: {
                Group {
                    if isAssistantAvailable {
                        Text("Für importierte Dateien ohne Kopfbereich. Das Sprachmodell läuft auf deinem Gerät.")
                    } else {
                        Text("Benötigt Apple Intelligence. Sie ist auf diesem Gerät nicht verfügbar oder aus.")
                    }
                }
                .foregroundStyle(.secondary)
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
        .themedBackground()
    }
}

#Preview {
    EditorSettingsView()
        .environment(ThemeStore())
        .frame(width: 620, height: 520)
}
