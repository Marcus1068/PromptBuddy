//
//  AppInfoCommands.swift
//  PromptBuddyiOS
//

import SwiftUI

/// Settings and About in the iPad menu bar, where the Mac has separate windows.
struct AppInfoCommands: Commands {
    let appState: AppPresentationState

    var body: some Commands {
        CommandGroup(replacing: .appInfo) {
            Button("Über PromptBuddy") {
                appState.showsAbout = true
            }
        }
        CommandGroup(replacing: .appSettings) {
            Button("Einstellungen …") {
                appState.showsSettings = true
            }
            .keyboardShortcut(",")
        }
    }
}
