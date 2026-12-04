//
//  WidgetSnapshotTests.swift
//  PromptBuddyTests
//

import Foundation
@testable import PromptBuddy
import SwiftData
import Testing

@MainActor
struct WidgetSnapshotTests {
    private let container = PersistenceController.makeInMemoryContainer()

    private func insert(
        _ title: String, favorite: Bool = false, usedAt: Date? = nil, content: String = "Text"
    ) -> Prompt {
        let prompt = Prompt(title: title, content: content)
        prompt.isFavorite = favorite
        prompt.lastUsedAt = usedAt
        container.mainContext.insert(prompt)
        return prompt
    }

    @Test func listsFavoritesThenRecentlyUsedThenTheRest() throws {
        let prompts = [
            insert("Zebra", favorite: true),
            insert("Alt", usedAt: .now.addingTimeInterval(-3600)),
            insert("Apfel", favorite: true),
            insert("Neu", usedAt: .now),
            insert("Nie benutzt"),
            insert("Auch nie")
        ]
        try container.mainContext.save()

        let titles = WidgetSnapshotBuilder.snapshot(from: prompts).items.map(\.title)

        #expect(titles == ["Apfel", "Zebra", "Neu", "Alt", "Auch nie", "Nie benutzt"])
    }

    @Test func keepsAtMostTheLimit() throws {
        let prompts = (1...(WidgetSnapshotBuilder.limit + 5)).map { insert("Prompt \($0)") }
        try container.mainContext.save()

        #expect(WidgetSnapshotBuilder.snapshot(from: prompts).items.count == WidgetSnapshotBuilder.limit)
    }

    @Test func usesTheStableIdentifierAndTags() throws {
        let prompt = insert("Review")
        let tag = PromptTag(name: "swift")
        container.mainContext.insert(tag)
        prompt.tags = [tag]
        let withoutIdentifier = insert("Alt")
        withoutIdentifier.uuid = nil
        try container.mainContext.save()

        let items = WidgetSnapshotBuilder.snapshot(from: [prompt, withoutIdentifier]).items

        #expect(items.map(\.id) == [prompt.uuid?.uuidString])
        #expect(items.first?.tags == ["swift"])
    }

    @Test func marksPromptsWithPlaceholders() throws {
        let prompts = [
            insert("Mit", favorite: true, content: "Installiere {{Version}}"),
            insert("Ohne", favorite: true, content: "Nur Text")
        ]
        try container.mainContext.save()

        let items = WidgetSnapshotBuilder.snapshot(from: prompts).items
        #expect(items.first { $0.title == "Mit" }?.hasPlaceholders == true)
        #expect(items.first { $0.title == "Ohne" }?.hasPlaceholders == false)
    }

    @Test func snapshotSurvivesEncoding() throws {
        let snapshot = WidgetSnapshot(items: [
            WidgetPromptItem(
                id: "1", title: "Titel", content: "Inhalt",
                hasPlaceholders: true, isFavorite: true, lastUsedAt: Date(timeIntervalSince1970: 100),
                tags: ["swift"]
            )
        ])
        let data = try JSONEncoder().encode(snapshot)
        #expect(try JSONDecoder().decode(WidgetSnapshot.self, from: data) == snapshot)
    }
}
