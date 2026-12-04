//
//  GetPromptTextIntent.swift
//  PromptBuddy
//

import AppIntents

/// Hands a prompt's text to the next action of a shortcut. Placeholders stay in the text, so a shortcut can
/// replace them itself, for example with "Replace Text".
struct GetPromptTextIntent: AppIntent {
    static let title: LocalizedStringResource = "Prompt-Text holen"
    static let description = IntentDescription(
        "Gibt den Text eines Prompts an die nächste Aktion weiter. Platzhalter bleiben im Text stehen."
    )
    static let supportedModes: IntentModes = .background

    @Parameter(title: "Prompt")
    var prompt: PromptEntity

    @Dependency private var library: LibraryModel

    static var parameterSummary: some ParameterSummary {
        Summary("Text von \(\.$prompt) holen")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        guard let stored = library.prompt(withUUID: prompt.id) else {
            throw PromptIntentError.promptNotFound
        }
        return .result(value: stored.content)
    }
}
