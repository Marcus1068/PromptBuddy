//
//  TagStoreTests.swift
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
struct TagStoreTests {
    private let container = PersistenceController.makeInMemoryContainer()
    private var context: ModelContext { container.mainContext }
    private var store: TagStore { TagStore(modelContext: context) }

    @Test func normalizesNames() {
        #expect(TagNameNormalizer.normalize("  #SwiftUI  ") == "SwiftUI")
        #expect(TagNameNormalizer.normalize("##Machine   Learning") == "Machine Learning")
        #expect(TagNameNormalizer.key(for: "Übersetzung") == TagNameNormalizer.key(for: "ubersetzung"))
    }

    @Test func splitsCommaSeparatedInputWithoutDuplicates() {
        #expect(TagNameNormalizer.split("Swift, #swift, , Review ") == ["Swift", "Review"])
    }

    @Test func reusesExistingTagIgnoringCase() throws {
        let first = try #require(store.tag(named: "SwiftUI"))
        let second = try #require(store.tag(named: "#swiftui"))
        #expect(first == second)
        #expect(store.allTags().count == 1)
        #expect(store.tag(named: "   ") == nil)
    }

    @Test func addsTagOnlyOnce() throws {
        let prompt = Prompt(title: "Test")
        context.insert(prompt)
        let tag = try #require(store.tag(named: "Swift"))
        store.add(tag, to: prompt)
        store.add(tag, to: prompt)
        #expect(prompt.tags?.count == 1)

        store.remove(tag, from: prompt)
        #expect(prompt.tags?.isEmpty == true)
    }

    @Test func mergesDuplicatesIntoOldestTag() throws {
        let older = PromptTag(name: "Swift")
        older.createdAt = .distantPast
        let newer = PromptTag(name: "swift")
        let prompt = Prompt(title: "Test")
        for model in [older, newer] as [any PersistentModel] {
            context.insert(model)
        }
        context.insert(prompt)
        prompt.tags = [newer]

        #expect(store.mergeDuplicates() == 1)
        try context.save()

        #expect(store.allTags().map(\.name) == ["Swift"])
        #expect(prompt.tags?.map(\.name) == ["Swift"])
    }

    @Test func renamingToExistingNameMergesTags() throws {
        let swift = try #require(store.tag(named: "Swift"))
        let ios = try #require(store.tag(named: "iOS"))
        let prompt = Prompt(title: "Test")
        context.insert(prompt)
        store.add(ios, to: prompt)

        let result = store.rename(ios, to: "SWIFT")
        try context.save()

        #expect(result == swift)
        #expect(store.allTags().count == 1)
        #expect(prompt.tags == [swift])
    }
}
