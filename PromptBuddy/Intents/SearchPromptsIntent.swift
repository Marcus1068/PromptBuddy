//
//  SearchPromptsIntent.swift
//  PromptBuddy
//

import AppIntents

/// Finds prompts whose title, text or tags contain a search text.
struct SearchPromptsIntent: AppIntent {
    static let title: LocalizedStringResource = "Prompts suchen"
    static let description = IntentDescription("Findet Prompts, deren Titel, Text oder Tags den Suchbegriff enthalten.")
    static let supportedModes: IntentModes = .background

    @Parameter(title: "Suchbegriff")
    var searchText: String

    @Dependency private var library: LibraryModel

    static var parameterSummary: some ParameterSummary {
        Summary("Prompts mit \(\.$searchText) suchen")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<[PromptEntity]> {
        .result(value: library.promptEntities(matching: searchText))
    }
}
