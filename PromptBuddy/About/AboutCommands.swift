//
//  AboutCommands.swift
//  PromptBuddy
//

import SwiftUI

/// Replaces the standard About panel with PromptBuddy's own About window.
/// Also hands the open-window action to `MainWindowOpener`, since commands exist from launch on.
struct AboutCommands: Commands {
    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        // A commands builder only accepts declarations here, so the result is bound to `_`.
        // swiftlint:disable:next redundant_discardable_let
        let _ = MainWindowOpener.remember(openWindow)

        CommandGroup(replacing: .appInfo) {
            Button("Über PromptBuddy") {
                openWindow(id: WindowID.about)
            }
        }
    }
}
