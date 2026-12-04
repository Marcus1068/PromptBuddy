//
//  FillPromptIntent.swift
//  PromptBuddy
//

import AppIntents

/// Opens the app with the fill-in sheet for a prompt with placeholders. Widget buttons use it, because a widget
/// can't ask for placeholder values itself. It always runs in the app, which brings itself forward for it.
struct FillPromptIntent: AppIntent {
    static let title: LocalizedStringResource = "Prompt ausfüllen"
    /// Only for widget buttons. Shortcuts use "Prompt kopieren", which asks for placeholders too.
    static let isDiscoverable = false
    static let supportedModes: IntentModes = .foreground

    @Parameter(title: "Prompt-ID")
    var promptID: String

    init() {}

    init(promptID: String) {
        self.promptID = promptID
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        if let id = UUID(uuidString: promptID) {
            PromptLinkRouter.handler?(.fill(id))
        }
        return .result()
    }
}
