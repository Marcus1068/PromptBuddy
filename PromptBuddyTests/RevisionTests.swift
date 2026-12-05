//
//  RevisionTests.swift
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
struct RevisionTests {
    private let container = PersistenceController.makeInMemoryContainer()
    private let library: LibraryModel

    init() {
        let defaults = UserDefaults(suiteName: "RevisionTests-\(UUID().uuidString)") ?? .standard
        library = LibraryModel(modelContext: container.mainContext, defaults: defaults)
    }

    private func makePrompt(content: String) -> Prompt {
        let prompt = Prompt(title: "Prompt", content: content)
        library.modelContext.insert(prompt)
        return prompt
    }

    // MARK: Diff

    @Test func diffMarksAddedAndRemovedLines() {
        let lines = TextDiff.lines(from: "eins\nzwei\ndrei", to: "eins\nvier\ndrei\nfünf")
        #expect(lines == [
            DiffLine(kind: .unchanged, text: "eins"),
            DiffLine(kind: .removed, text: "zwei"),
            DiffLine(kind: .added, text: "vier"),
            DiffLine(kind: .unchanged, text: "drei"),
            DiffLine(kind: .added, text: "fünf")
        ])
        #expect(TextDiff.changeCounts(of: lines) == (added: 2, removed: 1))
    }

    @Test func diffOfEqualTextsHasNoChanges() {
        let lines = TextDiff.lines(from: "a\nb", to: "a\nb")
        #expect(lines.allSatisfy { $0.kind == .unchanged })
        #expect(lines.count == 2)
    }

    // MARK: Recording

    @Test func theFirstChangeOfASessionKeepsTheOldState() {
        let prompt = makePrompt(content: "Alt")
        library.beginEditing(prompt)
        prompt.content = "Neu"
        library.recordRevisionIfNeeded(for: prompt)
        prompt.content = "Neuer"
        library.recordRevisionIfNeeded(for: prompt)

        #expect(prompt.sortedRevisions.map(\.content) == ["Alt"])
    }

    @Test func aSessionWithoutChangesKeepsNothing() {
        let prompt = makePrompt(content: "Gleich")
        library.beginEditing(prompt)
        library.recordRevisionIfNeeded(for: prompt)
        #expect(prompt.sortedRevisions.isEmpty)
    }

    @Test func eachSessionAddsOneVersion() {
        let prompt = makePrompt(content: "1")
        for next in ["2", "3"] {
            library.beginEditing(prompt)
            prompt.content = next
            library.recordRevisionIfNeeded(for: prompt)
        }
        #expect(prompt.sortedRevisions.count == 2)
        #expect(Set(prompt.sortedRevisions.map(\.content)) == ["1", "2"])
    }

    @Test func onlyTheNewestVersionsAreKept() {
        let prompt = makePrompt(content: "Start")
        let start = Date.now.addingTimeInterval(-10_000)
        for index in 0..<(RevisionPolicy.limit + 5) {
            let snapshot = PromptSnapshot(title: "Prompt", content: "Version \(index)", format: .markdown)
            library.addRevision(of: snapshot, to: prompt, date: start.addingTimeInterval(Double(index)))
        }
        let contents = prompt.sortedRevisions.map(\.content)
        #expect(contents.count == RevisionPolicy.limit)
        #expect(contents.first == "Version \(RevisionPolicy.limit + 4)")
        #expect(!contents.contains("Version 0"))
    }

    @Test func restoringKeepsTheCurrentStateAsAVersion() throws {
        let prompt = makePrompt(content: "Aktuell")
        library.addRevision(
            of: PromptSnapshot(title: "Früher", content: "Früher", format: .plainText),
            to: prompt,
            date: .now.addingTimeInterval(-60)
        )
        let old = try #require(prompt.sortedRevisions.first)

        library.restore(old, to: prompt)

        #expect(prompt.title == "Früher")
        #expect(prompt.content == "Früher")
        #expect(prompt.format == .plainText)
        #expect(prompt.sortedRevisions.first?.content == "Aktuell")
    }

    @Test func deletingAPromptDeletesItsVersions() throws {
        let prompt = makePrompt(content: "Weg")
        library.addRevision(of: PromptSnapshot(title: "x", content: "y", format: .markdown), to: prompt)
        library.delete(prompt)
        #expect(try library.modelContext.fetchCount(FetchDescriptor<PromptRevision>()) == 0)
    }

    @Test func policyRecordsOnlyRealChanges() {
        let base = PromptSnapshot(title: "T", content: "A", format: .markdown)
        let changed = PromptSnapshot(title: "T", content: "B", format: .markdown)
        #expect(RevisionPolicy.shouldRecord(baseline: base, current: changed, latest: nil))
        #expect(!RevisionPolicy.shouldRecord(baseline: base, current: base, latest: nil))
        #expect(!RevisionPolicy.shouldRecord(baseline: base, current: changed, latest: base))
        #expect(RevisionPolicy.excessCount(30) == 5)
        #expect(RevisionPolicy.excessCount(3) == 0)
    }
}
