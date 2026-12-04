//
//  NewPromptIntent.swift
//  PromptBuddy
//

import AppIntents

/// Opens the app with a new, empty prompt in the editor. The "Neuer Prompt" control uses it.
struct NewPromptIntent: AppIntent {
    static let title: LocalizedStringResource = "Neuer Prompt"
    /// Only for the control. Shortcuts have "Prompt erstellen", which takes the text right away.
    static let isDiscoverable = false
    static let supportedModes: IntentModes = .foreground

    @MainActor
    func perform() async throws -> some IntentResult {
        PromptLinkRouter.newPromptHandler?()
        return .result()
    }
}
