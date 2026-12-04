//
//  CreatePromptIntent.swift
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
