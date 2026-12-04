//
//  OpenPromptIntent.swift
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
