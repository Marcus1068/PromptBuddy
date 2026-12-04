//
//  PromptControlTests.swift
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
struct PromptControlTests {
    private let container = PersistenceController.makeInMemoryContainer()
    private let library: LibraryModel

    init() {
        let defaults = UserDefaults(suiteName: "PromptControlTests-\(UUID().uuidString)") ?? .standard
        library = LibraryModel(modelContext: container.mainContext, defaults: defaults)
    }

    private func item(_ id: String, title: String, placeholders: Bool = false) -> WidgetPromptItem {
        WidgetPromptItem(
            id: id, title: title, content: "Text", hasPlaceholders: placeholders, isFavorite: false, lastUsedAt: nil
        )
    }

    @Test func controlWithoutPromptIsUnconfigured() {
        let value = CopyPromptControlValue.resolve(nil, in: [item("A", title: "Review")])
        #expect(value == .unconfigured)
        #expect(!value.isConfigured)
    }

    @Test func controlShowsTheCurrentTitle() {
        let chosen = WidgetPromptEntity(item: item("A", title: "Alter Titel"))
        let value = CopyPromptControlValue.resolve(chosen, in: [item("A", title: "Neuer Titel", placeholders: true)])

        #expect(value.promptID == "A")
        #expect(value.title == "Neuer Titel")
        #expect(value.hasPlaceholders)
        #expect(value.systemImage == "curlybraces")
    }

    @Test func controlKeepsTheChoiceWithoutSnapshot() {
        let chosen = WidgetPromptEntity(item: item("A", title: "Review"))
        let value = CopyPromptControlValue.resolve(chosen, in: nil)

        #expect(value.promptID == "A")
        #expect(value.title == "Review")
        #expect(!value.isDeleted)
        #expect(value.systemImage == "doc.on.doc")
    }

    @Test func controlShowsADeletedPrompt() {
        let chosen = WidgetPromptEntity(item: item("A", title: "Review", placeholders: true))
        let value = CopyPromptControlValue.resolve(chosen, in: [item("B", title: "Anderer")])

        #expect(value.isDeleted)
        #expect(value.isConfigured)
        #expect(!value.hasPlaceholders)
        #expect(value.systemImage == "exclamationmark.triangle")
    }

    @Test func deletedPromptKeepsItsChoice() async throws {
        let entities = try await WidgetPromptQuery().entities(for: ["gibt-es-nicht"])

        let entity = try #require(entities.first)
        #expect(entity.id == "gibt-es-nicht")
        #expect(!entity.hasPlaceholders)
    }

    @Test func chosenPromptLookUpTellsTheCasesApart() {
        let items = [item("A", title: "Review")]

        #expect(ChosenWidgetPrompt.lookUp(nil, in: items) == .notChosen)
        #expect(ChosenWidgetPrompt.lookUp("A", in: items) == .found(items[0]))
        #expect(ChosenWidgetPrompt.lookUp("B", in: items) == .deleted)
        #expect(ChosenWidgetPrompt.lookUp("B", in: []) == .deleted)
        #expect(ChosenWidgetPrompt.lookUp("A", in: nil) == .unknown)
    }

    @Test func newPromptFromControlStartsUnderAll() throws {
        library.sidebarSelection = .favorites
        library.searchText = "Suche"

        library.startNewPrompt()

        let prompt = try #require(library.selectedPrompt)
        #expect(library.sidebarSelection == .all)
        #expect(library.searchText.isEmpty)
        #expect(!prompt.isFavorite)
        #expect(prompt.content.isEmpty)
    }
}
