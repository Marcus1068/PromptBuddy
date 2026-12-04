//
//  CreatePromptIntent.swift
//  PromptBuddy
//

import AppIntents

/// Saves text as a new prompt, for example text shared from another app into a shortcut.
struct CreatePromptIntent: AppIntent {
    static let title: LocalizedStringResource = "Neuer Prompt aus Text"
    static let description = IntentDescription(
        "Legt aus einem Text einen neuen Prompt an. Ohne Titel wird die erste Zeile zum Titel."
    )
    static let supportedModes: IntentModes = .background

    @Parameter(title: "Text", inputOptions: String.IntentInputOptions(multiline: true))
    var text: String

    @Parameter(title: "Titel")
    var title: String?

    @Dependency private var library: LibraryModel

    static var parameterSummary: some ParameterSummary {
        Summary("Prompt aus \(\.$text) anlegen") {
            \.$title
        }
    }

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<PromptEntity> & ProvidesDialog {
        guard let prompt = library.createPrompt(fromIntentText: text, title: title),
              let entity = PromptEntity(prompt: prompt) else {
            throw PromptIntentError.emptyText
        }
        return .result(value: entity, dialog: "„\(entity.title)“ wurde angelegt.")
    }
}
