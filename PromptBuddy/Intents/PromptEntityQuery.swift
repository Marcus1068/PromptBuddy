//
//  PromptEntityQuery.swift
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

/// Finds prompts for Shortcuts, Siri and Spotlight: by stored identifier, by typed text, and as suggestions
/// (favorites and recently used) for the picker.
struct PromptEntityQuery: EntityStringQuery {
    @Dependency private var library: LibraryModel

    func entities(for identifiers: [PromptEntity.ID]) async throws -> [PromptEntity] {
        await library.promptEntities(for: identifiers)
    }

    func entities(matching string: String) async throws -> [PromptEntity] {
        await library.promptEntities(matching: string)
    }

    func suggestedEntities() async throws -> [PromptEntity] {
        await library.suggestedPromptEntities()
    }
}
