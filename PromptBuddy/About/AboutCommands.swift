//
//  AboutCommands.swift
//  PromptBuddy
//

import SwiftUI

/// Replaces the standard About panel with PromptBuddy's own About window.
struct AboutCommands: Commands {
    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        CommandGroup(replacing: .appInfo) {
            Button("Über PromptBuddy") {
                openWindow(id: WindowID.about)
            }
        }
    }
}
