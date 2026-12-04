//
//  PromptFilterTests.swift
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
import SwiftData
import Testing

@MainActor
struct PromptFilterTests {
    private let container = PersistenceController.makeInMemoryContainer()
    private var context: ModelContext { container.mainContext }

    private func makePrompt(
        _ title: String,
        content: String = "",
        favorite: Bool = false,
        tags: [String] = []
    ) -> Prompt {
        let prompt = Prompt(title: title, content: content)
        prompt.isFavorite = favorite
        context.insert(prompt)
        let store = TagStore(modelContext: context)
        for name in tags {
            if let tag = store.tag(named: name) {
                store.add(tag, to: prompt)
            }
        }
        return prompt
    }

    @Test func filtersBySidebarScope() throws {
        let favorite = makePrompt("Favorit", favorite: true)
        let tagged = makePrompt("Getaggt", tags: ["Swift"])
        let plain = makePrompt("Ohne alles")
        try context.save()
        let all = [favorite, tagged, plain]
        let swiftTag = try #require(tagged.tags?.first)

        #expect(PromptFilter.filter(all, scope: .all, searchText: "").count == 3)
        #expect(PromptFilter.filter(all, scope: .favorites, searchText: "") == [favorite])
        #expect(Set(PromptFilter.filter(all, scope: .untagged, searchText: "")) == [favorite, plain])
        #expect(PromptFilter.filter(all, scope: .tag(swiftTag.persistentModelID), searchText: "") == [tagged])
    }

    @Test func searchesTitleContentAndTagsIgnoringCaseAndAccents() {
        let review = makePrompt("Code Review", content: "Prüfe den Code")
        let summary = makePrompt("Zusammenfassung", content: "Kurz und knapp", tags: ["Schreiben"])
        let all = [review, summary]

        #expect(PromptFilter.filter(all, scope: .all, searchText: "review") == [review])
        #expect(PromptFilter.filter(all, scope: .all, searchText: "prufe") == [review])
        #expect(PromptFilter.filter(all, scope: .all, searchText: "schreib") == [summary])
        #expect(PromptFilter.filter(all, scope: .all, searchText: "  ").count == 2)
    }

    @Test func requiresAllTokenTags() throws {
        let both = makePrompt("Beide", tags: ["Swift", "Review"])
        let one = makePrompt("Eins", tags: ["Swift"])
        try context.save()
        let tags = try #require(both.tags)

        let result = PromptFilter.filter([both, one], scope: .all, searchText: "", requiredTags: tags)
        #expect(result == [both])
    }

    @Test func sortsByTitleAndUsage() {
        let banana = makePrompt("Banane")
        let apple = makePrompt("apfel")
        let cherry = makePrompt("Kirsche")
        apple.useCount = 5
        cherry.useCount = 1

        #expect(PromptFilter.sorted([banana, apple, cherry], by: .title, ascending: true) == [apple, banana, cherry])
        let byUsage = PromptFilter.sorted([banana, apple, cherry], by: .useCount, ascending: false)
        #expect(byUsage == [apple, cherry, banana])
    }

    @Test func quickAccessPutsFavoritesThenRecentlyUsedFirst() {
        let old = makePrompt("Alt")
        let used = makePrompt("Benutzt")
        let favorite = makePrompt("Favorit", favorite: true)
        used.lastUsedAt = .now

        #expect(PromptFilter.quickAccessOrder([old, used, favorite]) == [favorite, used, old])
    }
}
