//
//  PromptDragAndDropTests.swift
//  PromptBuddyTests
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
