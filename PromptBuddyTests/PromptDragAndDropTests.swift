//
//  PromptDragAndDropTests.swift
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
struct PromptDragAndDropTests {
    private let container = PersistenceController.makeInMemoryContainer()
    private let library: LibraryModel

    init() {
        let defaults = UserDefaults(suiteName: "PromptDragAndDropTests-\(UUID().uuidString)") ?? .standard
        library = LibraryModel(modelContext: container.mainContext, defaults: defaults)
    }

    private func insert(_ title: String) throws -> (Prompt, PromptDragItem) {
        let prompt = Prompt(title: title, content: "Text von \(title)")
        container.mainContext.insert(prompt)
        return (prompt, try #require(PromptDragItem(prompt: prompt)))
    }

    @Test func dragItemCarriesIdentifierAndText() throws {
        let (prompt, item) = try insert("Review")
        #expect(item.promptID == prompt.uuid)
        #expect(item.content == "Text von Review")
    }

    @Test func dropOnSequenceAppendsSteps() throws {
        let (first, firstItem) = try insert("Eins")
        let (second, secondItem) = try insert("Zwei")
        let sequence = library.createSequence(select: false)

        #expect(library.drop([firstItem], on: .sequence(sequence)))
        #expect(library.drop([secondItem], on: .sequence(sequence)))

        #expect(sequence.orderedSteps.map(\.prompt) == [first, second])
    }

    @Test func dropOnTagAddsItOnce() throws {
        let (prompt, item) = try insert("Mail")
        let tag = try #require(library.tagStore.tag(named: "Arbeit"))

        library.drop([item], on: .tag(tag))
        library.drop([item], on: .tag(tag))

        #expect(prompt.tags == [tag])
    }

    @Test func dropOnFavoritesMarksPrompt() throws {
        let (prompt, item) = try insert("Lieblings")

        library.drop([item], on: .favorites)

        #expect(prompt.isFavorite)
    }

    @Test func unknownPromptIsRejected() {
        let item = PromptDragItem(promptID: UUID(), content: "Fremd")
        #expect(!library.drop([item], on: .favorites))
    }
}
