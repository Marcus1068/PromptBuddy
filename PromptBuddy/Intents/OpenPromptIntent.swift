//
//  OpenPromptIntent.swift
//  PromptBuddy
//

import AppIntents

/// Opens a prompt in the app. Spotlight uses it when someone taps a prompt in the search results.
struct OpenPromptIntent: OpenIntent {
    static let title: LocalizedStringResource = "Prompt öffnen"
    static let description = IntentDescription("Zeigt einen Prompt in PromptBuddy an.")

    @Parameter(title: "Prompt")
    var target: PromptEntity

    @Dependency private var library: LibraryModel

    init() {}

    init(target: PromptEntity) {
        self.target = target
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        guard let stored = library.prompt(withUUID: target.id) else {
            throw PromptIntentError.promptNotFound
        }
        library.reveal(stored)
        return .result()
    }
}
