//
//  SearchPromptsIntent.swift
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
