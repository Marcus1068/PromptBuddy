//
//  TagStoreTests.swift
//  PromptBuddyTests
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
