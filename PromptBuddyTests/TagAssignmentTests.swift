//
//  TagAssignmentTests.swift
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
struct TagAssignmentTests {
    private let container = PersistenceController.makeInMemoryContainer()
    private let library: LibraryModel

    init() {
        let defaults = UserDefaults(suiteName: "TagAssignmentTests-\(UUID().uuidString)") ?? .standard
        library = LibraryModel(modelContext: container.mainContext, defaults: defaults)
    }

    private var allTags: [PromptTag] { library.tagStore.allTags() }

    @Test func assignsExistingTagWithoutCreatingANewOne() {
        let first = library.createPrompt(title: "Erster")
        library.addTag(named: "Swift", to: first)
        let second = library.createPrompt(title: "Zweiter")

        library.addTag(named: "swift", to: second)

        #expect(allTags.count == 1)
        #expect(second.sortedTags.map(\.name) == ["Swift"])
        #expect(allTags.first?.promptCount == 2)
    }

    @Test func pickedSuggestionIsSplitIntoOneTag() {
        // A picked suggestion is inserted as "Name," and must yield exactly that tag.
        #expect(TagNameNormalizer.split("Code Review,") == ["Code Review"])
    }

    @Test func unassignedTagsExcludeAssignedAndFollowQuery() {
        let prompt = library.createPrompt(title: "Prompt")
        for name in ["Swift", "SwiftUI", "Schreiben"] {
            _ = library.tagStore.tag(named: name)
        }
        library.addTag(named: "Swift", to: prompt)

        let available = TagStore.unassigned(allTags, for: prompt).map(\.name)
        #expect(Set(available) == ["SwiftUI", "Schreiben"])

        let matching = TagStore.unassigned(allTags, for: prompt, matching: "swi").map(\.name)
        #expect(matching == ["SwiftUI"])
    }

    @Test func mostUsedTagsComeFirst() {
        let prompts = (1...2).map { library.createPrompt(title: "P\($0)") }
        let target = library.createPrompt(title: "Ziel")
        _ = library.tagStore.tag(named: "Alpha")
        prompts.forEach { library.addTag(named: "Zeta", to: $0) }

        let names = TagStore.unassigned(allTags, for: target).map(\.name)
        #expect(names == ["Zeta", "Alpha"])
    }
}
