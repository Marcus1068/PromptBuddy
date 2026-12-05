//
//  GetPromptTextIntent.swift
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
        return .result(value: stored.expandedContent)
    }
}
