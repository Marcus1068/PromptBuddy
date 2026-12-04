//
//  BackupTests.swift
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
struct BackupTests {
    private let source = PersistenceController.makeInMemoryContainer()
    private let target = PersistenceController.makeInMemoryContainer()

    /// Fills the source library with two tagged prompts, one untagged prompt and a sequence.
    private func makeSourceLibrary() throws {
        let context = source.mainContext
        let tagStore = TagStore(modelContext: context)

        let review = Prompt(title: "Code Review", content: "Prüfe den {{Sprache}}-Code.")
        review.isFavorite = true
        review.useCount = 7
        let tests = Prompt(title: "Tests", content: "Schreibe Tests.", format: .plainText)
        let summary = Prompt(title: "Zusammenfassung", content: "Fasse zusammen.")
        for prompt in [review, tests, summary] {
            context.insert(prompt)
        }

        let swift = try #require(tagStore.tag(named: "Swift"))
        swift.color = .orange
        tagStore.add(swift, to: review)
        tagStore.add(swift, to: tests)
        if let tag = tagStore.tag(named: "Review") { tagStore.add(tag, to: review) }

        let sequence = PromptSequence(name: "Pull Request", notes: "Vor jedem Merge")
        context.insert(sequence)
        for (position, prompt) in [tests, review, summary].enumerated() {
            let step = SequenceStep(position: position)
            context.insert(step)
            step.prompt = prompt
            step.sequence = sequence
        }
        try context.save()
    }

    private func roundTrip() throws -> LibraryBackup {
        let backup = BackupMaker.makeBackup(from: source.mainContext, appVersion: "1.0")
        return try BackupArchive.backup(from: BackupArchive.data(for: backup))
    }

    private func fetch<Model: PersistentModel>(_ type: Model.Type, in container: ModelContainer) -> [Model] {
        (try? container.mainContext.fetch(FetchDescriptor<Model>())) ?? []
    }

    @Test func archiveKeepsEverything() throws {
        try makeSourceLibrary()
        let backup = BackupMaker.makeBackup(from: source.mainContext, appVersion: "1.0")
        let restored = try roundTrip()

        #expect(restored.prompts.count == 3)
        #expect(restored.tags.map(\.name) == ["Review", "Swift"])
        #expect(restored.sequences.first?.steps.count == 3)
        #expect(restored.prompts.map(\.duplicateKey) == backup.prompts.map(\.duplicateKey))
    }

    @Test func archiveContainsReadablePromptFiles() throws {
        try makeSourceLibrary()
        let backup = BackupMaker.makeBackup(from: source.mainContext, appVersion: "1.0")
        let entries = try ZipArchive.entries(in: BackupArchive.data(for: backup))
        let paths = Set(entries.map(\.path))
        #expect(paths.contains("backup.json"))
        #expect(paths.contains("Prompts/Code Review.md"))
        #expect(paths.contains("Prompts/Tests.txt"))
    }

    @Test func restoresIntoAnEmptyLibrary() throws {
        try makeSourceLibrary()
        let summary = BackupRestorer(modelContext: target.mainContext).restore(try roundTrip())
        try target.mainContext.save()

        #expect(summary == BackupRestoreSummary(importedPrompts: 3, importedSequences: 1, importedTags: 2))

        let prompts = fetch(Prompt.self, in: target)
        let review = try #require(prompts.first { $0.title == "Code Review" })
        #expect(review.isFavorite)
        #expect(review.useCount == 7)
        #expect(review.sortedTags.map(\.name) == ["Review", "Swift"])
        #expect(fetch(PromptTag.self, in: target).first { $0.name == "Swift" }?.color == .orange)

        let sequence = try #require(fetch(PromptSequence.self, in: target).first)
        #expect(sequence.notes == "Vor jedem Merge")
        #expect(sequence.orderedSteps.compactMap(\.prompt?.title) == ["Tests", "Code Review", "Zusammenfassung"])
    }

    @Test func restoringTwiceSkipsEverything() throws {
        try makeSourceLibrary()
        let backup = try roundTrip()
        _ = BackupRestorer(modelContext: target.mainContext).restore(backup)
        try target.mainContext.save()

        let second = BackupRestorer(modelContext: target.mainContext).restore(backup)
        #expect(second == BackupRestoreSummary(skippedPrompts: 3, skippedSequences: 1))
        #expect(!second.importedAnything)
        #expect(fetch(Prompt.self, in: target).count == 3)
        #expect(fetch(PromptSequence.self, in: target).count == 1)
        #expect(fetch(PromptTag.self, in: target).count == 2)
    }

    @Test func restoringIntoTheSameLibraryChangesNothing() throws {
        try makeSourceLibrary()
        let summary = BackupRestorer(modelContext: source.mainContext).restore(try roundTrip())
        #expect(summary.skippedEntries == 4)
        #expect(fetch(Prompt.self, in: source).count == 3)
    }

    @Test func importsOnlyWhatIsMissing() throws {
        try makeSourceLibrary()
        let context = target.mainContext
        // Same prompt with extra whitespace and a tag that only differs in case.
        context.insert(Prompt(title: " Tests ", content: "Schreibe Tests.\n"))
        context.insert(PromptTag(name: "swift"))
        try context.save()

        let summary = BackupRestorer(modelContext: context).restore(try roundTrip())
        try context.save()

        let expected = BackupRestoreSummary(
            importedPrompts: 2, skippedPrompts: 1, importedSequences: 1, importedTags: 1
        )
        #expect(summary == expected)
        #expect(fetch(Prompt.self, in: target).count == 3)

        // The sequence uses the prompt that was already there.
        let sequence = try #require(fetch(PromptSequence.self, in: target).first)
        #expect(sequence.orderedSteps.first?.prompt?.title == " Tests ")
    }

    @Test func sequenceWithSameNameButOtherStepsIsImported() throws {
        try makeSourceLibrary()
        target.mainContext.insert(PromptSequence(name: "Pull Request"))
        try target.mainContext.save()

        let summary = BackupRestorer(modelContext: target.mainContext).restore(try roundTrip())
        #expect(summary.importedSequences == 1)
        #expect(fetch(PromptSequence.self, in: target).count == 2)
    }

    @Test func rejectsFilesThatAreNoBackup() throws {
        let otherZip = try ZipArchive.archive([ZipEntry(path: "notes.txt", contents: Data("x".utf8))])
        #expect(throws: BackupError.notABackup) { try BackupArchive.backup(from: otherZip) }
        #expect(throws: BackupError.notABackup) { try BackupArchive.backup(from: Data("nope".utf8)) }
    }

    @Test func rejectsBackupsFromNewerVersions() throws {
        let manifest = Data(#"{"formatVersion": 99}"#.utf8)
        let data = try ZipArchive.archive([ZipEntry(path: "backup.json", contents: manifest)])
        #expect(throws: BackupError.newerFormat) { try BackupArchive.backup(from: data) }
    }

    @Test func findsTheManifestInARepackedFolder() throws {
        try makeSourceLibrary()
        let entries = try ZipArchive.entries(in: BackupArchive.data(
            for: BackupMaker.makeBackup(from: source.mainContext, appVersion: "1.0")
        ))
        let repacked = entries.map { ZipEntry(path: "PromptBuddy Backup/\($0.path)", contents: $0.contents) }
        let backup = try BackupArchive.backup(from: ZipArchive.archive(repacked))
        #expect(backup.prompts.count == 3)
    }

    @Test func summaryMessageMentionsSkippedEntries() {
        let summary = BackupRestoreSummary(importedPrompts: 2, skippedPrompts: 3, importedSequences: 0)
        #expect(summary.message.contains("2"))
        #expect(summary.message.contains("3"))
    }
}
