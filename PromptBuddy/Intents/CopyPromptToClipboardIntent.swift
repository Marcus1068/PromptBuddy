//
//  CopyPromptToClipboardIntent.swift
//  PromptBuddy
//

import AppIntents

/// Copies a prompt from Shortcuts, Siri or Spotlight. A prompt without placeholders is copied in the background;
/// one with placeholders brings the app forward with the fill-in dialog, as in the app itself.
struct CopyPromptToClipboardIntent: AppIntent {
    static let title: LocalizedStringResource = "Prompt kopieren"
    static let description = IntentDescription(
        "Kopiert einen Prompt in die Zwischenablage. Hat er Platzhalter, öffnet sich PromptBuddy zum Ausfüllen."
    )
    static let supportedModes: IntentModes = [.background, .foreground(.dynamic)]

    @Parameter(title: "Prompt")
    var prompt: PromptEntity

    @Dependency private var library: LibraryModel

    static var parameterSummary: some ParameterSummary {
        Summary("\(\.$prompt) kopieren")
    }

    init() {}

    init(prompt: PromptEntity) {
        self.prompt = prompt
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard let stored = library.prompt(withUUID: prompt.id) else {
            throw PromptIntentError.promptNotFound
        }
        let title = stored.displayTitle

        if stored.placeholders.isEmpty {
            library.copy(stored)
            return .result(dialog: "„\(title)“ ist in der Zwischenablage.")
        }

        // Ask for the switch before anything is shown, so a restart of perform() repeats nothing.
        if systemContext.currentMode == .background {
            guard systemContext.currentMode.canContinueInForeground else {
                throw needsToContinueInForegroundError(
                    "„\(title)“ hat Platzhalter. Öffne PromptBuddy, um sie auszufüllen."
                )
            }
            try await continueInForeground(alwaysConfirm: false)
        }
        library.reveal(stored)
        library.copy(stored)
        return .result(dialog: "Fülle die Platzhalter von „\(title)“ aus.")
    }
}
