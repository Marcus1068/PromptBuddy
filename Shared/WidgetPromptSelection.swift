//
//  WidgetPromptSelection.swift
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

import Foundation

/// Chooses the prompts a list widget shows from the snapshot.
nonisolated enum WidgetPromptSelection {
    static func items(from items: [WidgetPromptItem], source: WidgetPromptSource, tag: String?) -> [WidgetPromptItem] {
        switch source {
        case .favorites:
            return byTitle(items.filter(\.isFavorite))
        case .recentlyUsed:
            return items
                .filter { $0.lastUsedAt != nil }
                .sorted { ($0.lastUsedAt ?? .distantPast) > ($1.lastUsedAt ?? .distantPast) }
        case .tag:
            guard let tag else { return [] }
            return byTitle(items.filter { $0.tags.contains(tag) })
        }
    }

    /// All tag names in the snapshot, sorted.
    static func tags(in items: [WidgetPromptItem]) -> [String] {
        Set(items.flatMap(\.tags)).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    private static func byTitle(_ items: [WidgetPromptItem]) -> [WidgetPromptItem] {
        items.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }
}
