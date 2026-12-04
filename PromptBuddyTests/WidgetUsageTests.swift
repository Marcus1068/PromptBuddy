//
//  WidgetUsageTests.swift
//  PromptBuddyTests
//

import Foundation
@testable import PromptBuddy
import SwiftData
import Testing

@MainActor
struct WidgetUsageTests {
    private let container = PersistenceController.makeInMemoryContainer()
    private let library: LibraryModel
    private let log = WidgetUsageLog(
        directory: FileManager.default.temporaryDirectory.appending(path: "WidgetUsageTests-\(UUID().uuidString)")
    )

    init() {
        let defaults = UserDefaults(suiteName: "WidgetUsageTests-\(UUID().uuidString)") ?? .standard
        library = LibraryModel(modelContext: container.mainContext, defaults: defaults)
    }

    private func insert(_ title: String, content: String = "Text") -> Prompt {
        let prompt = Prompt(title: title, content: content)
        container.mainContext.insert(prompt)
        return prompt
    }

    @Test func logKeepsEventsUntilRemoved() {
        let date = Date(timeIntervalSince1970: 1000)
        log.record(promptID: "A", at: date)
        log.record(promptID: "B", at: date)

        let pending = log.pendingEvents()
        #expect(Set(pending.map(\.event.promptID)) == ["A", "B"])

        log.remove(pending.map(\.file))
        #expect(log.pendingEvents().isEmpty)
    }

    @Test func widgetCopiesCountAsUse() throws {
        let prompt = insert("Review")
        let id = try #require(prompt.uuid?.uuidString)
        let later = Date.now.addingTimeInterval(60)
        log.record(promptID: id, at: .now)
        log.record(promptID: id, at: later)
        log.record(promptID: UUID().uuidString)

        library.applyWidgetUsage(from: log)

        #expect(prompt.useCount == 2)
        #expect(prompt.lastUsedAt == later)
        #expect(log.pendingEvents().isEmpty)
    }

    @Test func olderWidgetCopyKeepsANewerUse() throws {
        let prompt = insert("Review")
        prompt.lastUsedAt = .now
        let newer = try #require(prompt.lastUsedAt)
        log.record(promptID: try #require(prompt.uuid?.uuidString), at: newer.addingTimeInterval(-3600))

        library.applyWidgetUsage(from: log)

        #expect(prompt.lastUsedAt == newer)
    }

    @Test func openLinkShowsThePrompt() throws {
        let prompt = insert("Ziel")
        library.sidebarSelection = .favorites

        library.open(.open(try #require(prompt.uuid)))

        #expect(library.selectedPrompt === prompt)
        #expect(library.fillRequest == nil)
    }

    @Test func fillLinkAsksForPlaceholderValues() throws {
        let prompt = insert("Server", content: "Installiere {{Version}}")

        library.handle(PromptDeepLink.fill(try #require(prompt.uuid)).url)

        #expect(library.selectedPrompt === prompt)
        #expect(library.fillRequest?.prompt === prompt)
    }

    @Test func unknownPromptShowsAMessage() {
        library.open(.fill(UUID()))

        #expect(library.alertMessage != nil)
    }
}
