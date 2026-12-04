//
//  WidgetPromptEntity.swift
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

/// A prompt to choose in the widget settings. Read from the widget snapshot, so the widget extension can offer it
/// without the library. The app's own `PromptEntity` needs the library and serves Shortcuts and Siri.
nonisolated struct WidgetPromptEntity: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Prompt"
    static let defaultQuery = WidgetPromptQuery()

    /// The prompt's `uuid`.
    let id: String
    let title: String
    let hasPlaceholders: Bool

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "\(title)",
            image: .init(systemName: hasPlaceholders ? "curlybraces" : "text.bubble")
        )
    }

    init(item: WidgetPromptItem) {
        id = item.id
        title = item.title
        hasPlaceholders = item.hasPlaceholders
    }

    /// Stands in for a chosen prompt the snapshot doesn't have, so the widget or control keeps the choice and can
    /// tell that the prompt was deleted, instead of the system dropping the choice as if none was made.
    /// - Parameter isDeleted: Whether there is a snapshot without the prompt. Without a snapshot nothing is known.
    init(missingID id: String, isDeleted: Bool) {
        self.id = id
        title = isDeleted
            ? String(localized: "Gelöschter Prompt", comment: "A chosen prompt that was deleted.")
            : String(localized: "Prompt", comment: "A prompt chosen in a widget before the app listed its prompts.")
        hasPlaceholders = false
    }
}

/// Finds prompts in the widget snapshot by identifier or by title.
nonisolated struct WidgetPromptQuery: EntityStringQuery {
    /// The chosen prompts. One the snapshot lacks gets a stand-in, so its choice survives the deletion.
    func entities(for identifiers: [String]) async throws -> [WidgetPromptEntity] {
        let items = WidgetSnapshot.load()?.items
        return identifiers.map { id in
            if let item = items?.first(where: { $0.id == id }) {
                return WidgetPromptEntity(item: item)
            }
            return WidgetPromptEntity(missingID: id, isDeleted: items != nil)
        }
    }

    func entities(matching string: String) async throws -> [WidgetPromptEntity] {
        let items = WidgetSnapshot.load()?.items ?? []
        return items
            .filter { $0.title.localizedStandardContains(string) }
            .map(WidgetPromptEntity.init(item:))
    }

    func suggestedEntities() async throws -> [WidgetPromptEntity] {
        (WidgetSnapshot.load()?.items ?? []).map(WidgetPromptEntity.init(item:))
    }
}
