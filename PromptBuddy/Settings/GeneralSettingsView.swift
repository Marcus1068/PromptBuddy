//
//  GeneralSettingsView.swift
//  PromptBuddy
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
}
#endif
