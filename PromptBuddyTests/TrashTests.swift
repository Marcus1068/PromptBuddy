//
//  TrashTests.swift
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
struct TrashTests {
    private let container = PersistenceController.makeInMemoryContainer()
    private let library: LibraryModel

    init() {
        let defaults = UserDefaults(suiteName: "TrashTests-\(UUID().uuidString)") ?? .standard
        library = LibraryModel(modelContext: container.mainContext, defaults: defaults)
    }

    private func makePrompt(_ title: String) -> Prompt {
        let prompt = Prompt(title: title, content: "Text")
        library.modelContext.insert(prompt)
        return prompt
    }

    private func allPrompts() throws -> [Prompt] {
        try library.modelContext.fetch(FetchDescriptor<Prompt>())
    }

    // MARK: Rules

    @Test func promptsExpireAfterThirtyDays() throws {
        let calendar = Calendar(identifier: .gregorian)
        let now = try #require(calendar.date(from: DateComponents(year: 2026, month: 6, day: 30, hour: 12)))
        let dates: [Date?] = [
            nil,
            calendar.date(byAdding: .day, value: -29, to: now),
            calendar.date(byAdding: .day, value: -30, to: now),
            calendar.date(byAdding: .day, value: -45, to: now)
        ]
        #expect(PromptTrash.expiredIndices(of: dates, now: now, calendar: calendar) == [2, 3])
    }

    @Test func daysRemainingCountsDownToZero() throws {
        let calendar = Calendar(identifier: .gregorian)
        let now = try #require(calendar.date(from: DateComponents(year: 2026, month: 6, day: 30, hour: 12)))
        let yesterday = try #require(calendar.date(byAdding: .day, value: -1, to: now))
        let longAgo = try #require(calendar.date(byAdding: .day, value: -40, to: now))
        let aMomentAgo = now.addingTimeInterval(-60)
        #expect(PromptTrash.daysRemaining(forDeletionAt: now, now: now, calendar: calendar) == 30)
        #expect(PromptTrash.daysRemaining(forDeletionAt: aMomentAgo, now: now, calendar: calendar) == 30)
        #expect(PromptTrash.daysRemaining(forDeletionAt: yesterday, now: now, calendar: calendar) == 29)
        #expect(PromptTrash.daysRemaining(forDeletionAt: longAgo, now: now, calendar: calendar) == 0)
    }

    // MARK: Library actions

    @Test func trashedPromptsShowOnlyInTheTrash() {
        let kept = makePrompt("Bleibt")
        let trashed = makePrompt("Weg")
        trashed.isFavorite = true
        library.moveToTrash(trashed)

        #expect(trashed.isTrashed)
        #expect(PromptFilter.filter([kept, trashed], scope: .all, searchText: "") == [kept])
        #expect(PromptFilter.filter([kept, trashed], scope: .favorites, searchText: "").isEmpty)
        #expect(PromptFilter.filter([kept, trashed], scope: .trash, searchText: "") == [trashed])
    }

    @Test func movingToTrashClearsTheSelection() {
        let prompt = makePrompt("Ausgewählt")
        library.selectedPrompt = prompt
        library.moveToTrash(prompt)
        #expect(library.selectedPrompt == nil)
    }

    @Test func restoringBringsThePromptBackIntoItsSequences() {
        let sequence = library.createSequence(named: "Ablauf", select: false)
        let first = makePrompt("Eins")
        let second = makePrompt("Zwei")
        library.append(first, to: sequence)
        library.append(second, to: sequence)

        library.moveToTrash(first)
        #expect(sequence.orderedSteps.compactMap(\.prompt?.title) == ["Zwei"])

        library.restoreFromTrash(first)
        #expect(!first.isTrashed)
        #expect(sequence.orderedSteps.compactMap(\.prompt?.title) == ["Eins", "Zwei"])
    }

    @Test func movingStepsKeepsHiddenStepsInPlace() {
        let sequence = library.createSequence(named: "Ablauf", select: false)
        let prompts = ["A", "B", "C"].map(makePrompt)
        for prompt in prompts {
            library.append(prompt, to: sequence)
        }
        library.moveToTrash(prompts[1])
        // Visible: A, C. Move C before A.
        library.moveSteps(in: sequence, from: IndexSet([1]), to: 0)
        #expect(sequence.orderedSteps.compactMap(\.prompt?.title) == ["C", "A"])

        library.restoreFromTrash(prompts[1])
        #expect(sequence.orderedSteps.compactMap(\.prompt?.title) == ["C", "B", "A"])
    }

    @Test func trashedPromptsDontCountForTags() {
        let prompt = makePrompt("Getaggt")
        library.addTag(named: "Arbeit", to: prompt)
        let tag = try? #require(prompt.tags?.first)
        #expect(tag?.promptCount == 1)
        library.moveToTrash(prompt)
        #expect(tag?.promptCount == 0)
    }

    @Test func deletionGoesToTheTrashFirstAndAsksForTrashedPrompts() {
        let prompt = makePrompt("Zweistufig")
        library.requestDeletion(of: prompt)
        #expect(prompt.isTrashed)
        #expect(library.promptPendingDeletion == nil)

        library.requestDeletion(of: prompt)
        #expect(library.promptPendingDeletion == prompt)
    }

    @Test func emptyingTheTrashDeletesOnlyTrashedPrompts() throws {
        _ = makePrompt("Bleibt")
        let trashed = makePrompt("Weg")
        library.moveToTrash(trashed)

        library.emptyTrash()
        #expect(try allPrompts().map(\.title) == ["Bleibt"])
    }

    @Test func expiredPromptsArePurged() throws {
        let fresh = makePrompt("Frisch")
        let old = makePrompt("Alt")
        library.moveToTrash(fresh)
        library.moveToTrash(old)
        old.deletedAt = Date.now.addingTimeInterval(-31 * 24 * 60 * 60)

        library.purgeExpiredTrash()
        #expect(try allPrompts().map(\.title) == ["Frisch"])
    }

    @Test func backupsLeaveOutTrashedPrompts() {
        _ = makePrompt("Bleibt")
        library.moveToTrash(makePrompt("Weg"))
        let backup = BackupMaker.makeBackup(from: library.modelContext, appVersion: "1.0")
        #expect(backup.prompts.map(\.title) == ["Bleibt"])
    }
}
