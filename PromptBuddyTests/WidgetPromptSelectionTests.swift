//
//  WidgetPromptSelectionTests.swift
//  PromptBuddyTests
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
@testable import PromptBuddy
import Testing

struct WidgetPromptSelectionTests {
    private func item(
        _ title: String, favorite: Bool = false, usedAt: Date? = nil, tags: [String] = []
    ) -> WidgetPromptItem {
        WidgetPromptItem(
            id: title, title: title, content: "Text",
            hasPlaceholders: false, isFavorite: favorite, lastUsedAt: usedAt, tags: tags
        )
    }

    private var items: [WidgetPromptItem] {
        [
            item("Zebra", favorite: true, tags: ["tier"]),
            item("Apfel", favorite: true, usedAt: .now.addingTimeInterval(-60), tags: ["obst"]),
            item("Neu", usedAt: .now, tags: ["tier", "obst"]),
            item("Nie benutzt")
        ]
    }

    @Test func favoritesAreSortedByTitle() {
        let titles = WidgetPromptSelection.items(from: items, source: .favorites, tag: nil).map(\.title)
        #expect(titles == ["Apfel", "Zebra"])
    }

    @Test func recentlyUsedAreNewestFirst() {
        let titles = WidgetPromptSelection.items(from: items, source: .recentlyUsed, tag: nil).map(\.title)
        #expect(titles == ["Neu", "Apfel"])
    }

    @Test func tagShowsItsPromptsOrNothingWithoutATag() {
        #expect(WidgetPromptSelection.items(from: items, source: .tag, tag: "tier").map(\.title) == ["Neu", "Zebra"])
        #expect(WidgetPromptSelection.items(from: items, source: .tag, tag: nil).isEmpty)
    }

    @Test func tagsAreUniqueAndSorted() {
        #expect(WidgetPromptSelection.tags(in: items) == ["obst", "tier"])
    }
}
