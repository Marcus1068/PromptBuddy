//
//  GeneralSettingsView.swift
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

#if os(macOS)
import SwiftUI

/// Settings tab for starting at login and for where PromptBuddy shows up: menu bar and Dock.
struct GeneralSettingsView: View {
    @Environment(MenuBarSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings

        Form {
            Section {
                Toggle("Bei der Anmeldung starten", isOn: launchesAtLogin)

                if settings.loginItemStatus == .requiresApproval {
                    LabeledContent {
                        Button("Anmeldeobjekte öffnen …") {
                            SystemLoginItem.openLoginItemsSettings()
                        }
                    } label: {
                        Text("Erlaube PromptBuddy noch in den Systemeinstellungen unter „Anmeldeobjekte“.")
                            .foregroundStyle(.secondary)
                    }
                }

                if let error = settings.loginItemError {
                    Text("Der Start bei der Anmeldung ließ sich nicht ändern: \(error)")
                        .foregroundStyle(.red)
                }
            } footer: {
                Text("Ist das Dock-Symbol aus, startet PromptBuddy dabei still in die Menüleiste, ohne Fenster.")
                    .foregroundStyle(.secondary)
            }

            Section {
                Toggle("Symbol in der Menüleiste anzeigen", isOn: $settings.showsMenuBarIcon)
                Toggle("Im Dock anzeigen", isOn: $settings.showsDockIcon)
            } header: {
                Text("Menüleiste und Dock")
            } footer: {
                // One literal, split with line continuations, so it stays a single localizable key.
                Text("""
                    Ohne Dock-Symbol läuft PromptBuddy als Menüleisten-App. Solange eines seiner Fenster offen ist, \
                    erscheint das Symbol trotzdem, damit Menüs und Tastenkürzel funktionieren. \
                    Beide Symbole lassen sich nicht gleichzeitig ausblenden.
                    """)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .themedBackground()
        .task {
            settings.refreshLoginItemStatus()
        }
    }

    private var launchesAtLogin: Binding<Bool> {
        Binding {
            settings.launchesAtLogin
        } set: { isOn in
            settings.setLaunchesAtLogin(isOn)
        }
    }
}

#Preview {
    GeneralSettingsView()
        .environment(MenuBarSettings(setActivationPolicy: { _ in }))
        .environment(ThemeStore())
}
#endif
