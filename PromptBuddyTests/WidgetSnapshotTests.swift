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

    @Test func listsFavoritesByTitleThenRecentlyUsed() throws {
        let prompts = [
            insert("Zebra", favorite: true),
            insert("Alt", usedAt: .now.addingTimeInterval(-3600)),
            insert("Apfel", favorite: true),
            insert("Neu", usedAt: .now),
            insert("Nie benutzt")
        ]
        try container.mainContext.save()

        let titles = WidgetSnapshotBuilder.snapshot(from: prompts).items.map(\.title)

        #expect(titles == ["Apfel", "Zebra", "Neu", "Alt"])
    }

    @Test func keepsAtMostTheLimit() throws {
        let prompts = (1...20).map { insert("Prompt \($0)", favorite: true) }
        try container.mainContext.save()

        #expect(WidgetSnapshotBuilder.snapshot(from: prompts).items.count == WidgetSnapshotBuilder.limit)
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

    @Test func promptReferenceRoundTrips() throws {
        let prompt = insert("Code Review")
        try container.mainContext.save()

        let string = try #require(PromptReference.string(for: prompt))
        #expect(PromptReference.identifier(from: string) == prompt.persistentModelID)
        #expect(PromptReference.identifier(from: "kein Base64") == nil)
    }

    @Test func snapshotSurvivesEncoding() throws {
        let snapshot = WidgetSnapshot(items: [
            WidgetPromptItem(
                id: "1", title: "Titel", content: "Inhalt",
                hasPlaceholders: true, isFavorite: true, lastUsedAt: Date(timeIntervalSince1970: 100)
            )
        ])
        let data = try JSONEncoder().encode(snapshot)
        #expect(try JSONDecoder().decode(WidgetSnapshot.self, from: data) == snapshot)
    }
}
