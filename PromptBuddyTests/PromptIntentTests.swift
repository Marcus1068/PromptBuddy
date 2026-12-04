//
//  PromptIntentTests.swift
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
struct PromptIntentTests {
    private let container = PersistenceController.makeInMemoryContainer()
    private let library: LibraryModel

    init() {
        let defaults = UserDefaults(suiteName: "PromptIntentTests-\(UUID().uuidString)") ?? .standard
        library = LibraryModel(modelContext: container.mainContext, defaults: defaults)
    }

    @discardableResult
    private func insert(
        _ title: String,
        content: String = "Text",
        favorite: Bool = false,
        lastUsed: Date? = nil
    ) -> Prompt {
        let prompt = Prompt(title: title, content: content)
        prompt.isFavorite = favorite
        prompt.lastUsedAt = lastUsed
        container.mainContext.insert(prompt)
        return prompt
    }

    @Test func newPromptsGetAnIdentifier() {
        #expect(Prompt(title: "A").uuid != nil)
    }

    @Test func missingIdentifiersAreAssignedOnce() throws {
        let prompt = insert("Alt")
        prompt.uuid = nil

        library.assignMissingIdentifiers()
        let assigned = try #require(prompt.uuid)
        library.assignMissingIdentifiers()

        #expect(prompt.uuid == assigned)
    }

    @Test func entitiesAreFoundByIdentifier() throws {
        let first = insert("Eins")
        insert("Zwei")
        let id = try #require(first.uuid)

        let entities = library.promptEntities(for: [id, UUID()])

        #expect(entities.map(\.title) == ["Eins"])
        #expect(library.prompt(withUUID: id) === first)
    }

    @Test func entityDescribesThePrompt() throws {
        let prompt = insert("Review", content: "Prüfe {{Sprache}}-Code", favorite: true)
        let entity = try #require(PromptEntity(prompt: prompt))

        #expect(entity.id == prompt.uuid)
        #expect(entity.content == "Prüfe {{Sprache}}-Code")
        #expect(entity.isFavorite)
        #expect(entity.hasPlaceholders)
    }

    @Test func searchMatchesTitleAndText() {
        insert("Code Review", content: "Swift")
        insert("Mail", content: "Bitte prüfe den Code")
        insert("Rezept", content: "Kuchen")

        #expect(library.promptEntities(matching: "code").map(\.title) == ["Code Review", "Mail"])
    }

    @Test func suggestionsListFavoritesThenRecentlyUsed() {
        insert("Zebra", favorite: true)
        insert("Apfel", favorite: true)
        insert("Neu", lastUsed: .now)
        insert("Alt", lastUsed: .now.addingTimeInterval(-3600))
        insert("Nie benutzt")

        #expect(library.suggestedPromptEntities().map(\.title) == ["Apfel", "Zebra", "Neu", "Alt"])
    }

    @Test func createdPromptUsesGivenOrSuggestedTitle() throws {
        let titled = try #require(library.createPrompt(fromIntentText: "  Inhalt  ", title: "Mein Titel"))
        #expect(titled.title == "Mein Titel")
        #expect(titled.content == "Inhalt")

        let untitled = try #require(library.createPrompt(fromIntentText: "Erste Zeile\nMehr Text", title: nil))
        #expect(untitled.displayTitle == "Erste Zeile")

        #expect(library.createPrompt(fromIntentText: "   ", title: nil) == nil)
    }

    @Test func revealSelectsThePromptInAllPrompts() {
        let prompt = insert("Ziel")
        library.sidebarSelection = .favorites
        library.searchText = "anderes"

        library.reveal(prompt)

        #expect(library.sidebarSelection == .all)
        #expect(library.searchText.isEmpty)
        #expect(library.selectedPrompt === prompt)
    }

    @Test func spotlightRemovesOnlyDeletedPrompts() {
        let kept = UUID()
        let deleted = UUID()

        let removed = SpotlightIndexer.removedIdentifiers(previous: [kept, deleted], current: [kept, UUID()])

        #expect(removed == [deleted])
    }
}
