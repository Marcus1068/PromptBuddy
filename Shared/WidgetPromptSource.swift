//
//  WidgetPromptSource.swift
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

/// Which prompts a list widget shows. The raw values are stored in the widget configuration: never change them.
nonisolated enum WidgetPromptSource: String, AppEnum {
    case favorites
    case recentlyUsed
    case tag

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Quelle"

    static let caseDisplayRepresentations: [WidgetPromptSource: DisplayRepresentation] = [
        .favorites: DisplayRepresentation(title: "Favoriten", image: .init(systemName: "star")),
        .recentlyUsed: DisplayRepresentation(title: "Zuletzt verwendet", image: .init(systemName: "clock")),
        .tag: DisplayRepresentation(title: "Tag", image: .init(systemName: "tag"))
    ]
}
