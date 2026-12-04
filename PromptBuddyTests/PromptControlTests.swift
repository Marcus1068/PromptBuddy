//
//  PromptControlTests.swift
//  PromptBuddyTests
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

    @Test func controlKeepsTheChoiceWhenTheSnapshotLacksIt() {
        let chosen = WidgetPromptEntity(item: item("A", title: "Review"))
        let value = CopyPromptControlValue.resolve(chosen, in: [])

        #expect(value.promptID == "A")
        #expect(value.title == "Review")
        #expect(value.systemImage == "doc.on.doc")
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
