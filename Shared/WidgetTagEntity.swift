//
//  WidgetTagEntity.swift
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

/// A tag to choose in the widget settings. The name is the identifier, because the widgets only know names.
nonisolated struct WidgetTagEntity: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Tag"
    static let defaultQuery = WidgetTagQuery()

    let id: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(id)", image: .init(systemName: "tag"))
    }
}

/// Offers the tags of the prompts in the widget snapshot.
nonisolated struct WidgetTagQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [WidgetTagEntity] {
        identifiers.map(WidgetTagEntity.init(id:))
    }

    func suggestedEntities() async throws -> [WidgetTagEntity] {
        WidgetPromptSelection.tags(in: WidgetSnapshot.load()?.items ?? []).map(WidgetTagEntity.init(id:))
    }
}
