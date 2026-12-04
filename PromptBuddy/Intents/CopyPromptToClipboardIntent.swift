//
//  CopyPromptToClipboardIntent.swift
//  PromptBuddy
//
//  Copyright (C) 2026 Marcus Deuß
//  SPDX-License-Identifier: GPL-3.0-or-later
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.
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
