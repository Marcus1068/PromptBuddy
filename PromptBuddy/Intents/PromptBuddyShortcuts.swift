//
//  PromptBuddyShortcuts.swift
//  PromptBuddy
//

import AppIntents

/// The shortcuts that are ready without setup, for Siri, Spotlight and the Action button.
/// The phrases are a contract with users once shipped: add new ones, don't rename or remove them.
struct PromptBuddyShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: CopyPromptToClipboardIntent(),
            phrases: [
                "Kopiere \(\.$prompt) mit \(.applicationName)",
                "Prompt mit \(.applicationName) kopieren",
                "Prompt aus \(.applicationName) kopieren"
            ],
            shortTitle: "Prompt kopieren",
            systemImageName: "doc.on.doc"
        )
        AppShortcut(
            intent: OpenPromptIntent(),
            phrases: [
                "Öffne \(\.$target) in \(.applicationName)",
                "Prompt in \(.applicationName) öffnen"
            ],
            shortTitle: "Prompt öffnen",
            systemImageName: "text.bubble"
        )
        AppShortcut(
            intent: CreatePromptIntent(),
            phrases: [
                "Neuer Prompt in \(.applicationName)",
                "Prompt in \(.applicationName) anlegen"
            ],
            shortTitle: "Neuer Prompt",
            systemImageName: "square.and.pencil"
        )
    }
}
