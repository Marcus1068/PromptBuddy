//
//  SequenceExportTests.swift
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

/// Exporting a single sequence with its prompts, and importing that file into another library.
@MainActor
struct SequenceExportTests {
    private let source = PersistenceController.makeInMemoryContainer()
    private let target = PersistenceController.makeInMemoryContainer()

    /// A library with a sequence that uses "Entwurf" twice, and a prompt that belongs to no sequence.
    private func makeSequence() throws -> PromptSequence {
        let context = source.mainContext
        let tagStore = TagStore(modelContext: context)
        let draft = Prompt(title: "Entwurf", content: "Schreibe einen Entwurf über {{Thema}}.")
        let polish = Prompt(title: "Feinschliff", content: "Verbessere den Stil.")
        let unrelated = Prompt(title: "Unbeteiligt", content: "Gehört zu keinem Ablauf.")
        for prompt in [draft, polish, unrelated] {
            context.insert(prompt)
        }
        let blog = try #require(tagStore.tag(named: "Blog"))
        tagStore.add(blog, to: draft)
        let other = try #require(tagStore.tag(named: "Anderes"))
        tagStore.add(other, to: unrelated)

        let sequence = PromptSequence(name: "Blogartikel", notes: "Für den Firmenblog")
        context.insert(sequence)
        for (position, prompt) in [draft, polish, draft].enumerated() {
            let step = SequenceStep(position: position)
            context.insert(step)
            step.prompt = prompt
            step.sequence = sequence
        }
        try context.save()
        return sequence
    }

    private func fetch<Model: PersistentModel>(_ type: Model.Type, in container: ModelContainer) -> [Model] {
        (try? container.mainContext.fetch(FetchDescriptor<Model>())) ?? []
    }

    @Test func containsOnlyTheSequenceWithItsPromptsAndTags() throws {
        let sequence = try makeSequence()
        let backup = BackupMaker.makeBackup(of: sequence, appVersion: "1.0")

        #expect(backup.sequences.map(\.name) == ["Blogartikel"])
        #expect(backup.sequences.first?.steps.count == 3)
        #expect(backup.prompts.map(\.title).sorted() == ["Entwurf", "Feinschliff"])
        #expect(backup.tags.map(\.name) == ["Blog"])
    }

    @Test func restoresIntoAnEmptyLibrary() throws {
        let sequence = try makeSequence()
        let data = try BackupArchive.data(for: BackupMaker.makeBackup(of: sequence, appVersion: "1.0"))
        let summary = BackupRestorer(modelContext: target.mainContext).restore(try BackupArchive.backup(from: data))
        try target.mainContext.save()

        #expect(summary == BackupRestoreSummary(importedPrompts: 2, importedSequences: 1, importedTags: 1))
        let restored = try #require(fetch(PromptSequence.self, in: target).first)
        #expect(restored.notes == "Für den Firmenblog")
        #expect(restored.orderedSteps.compactMap(\.prompt?.title) == ["Entwurf", "Feinschliff", "Entwurf"])
    }

    @Test func reusesPromptsTheLibraryAlreadyHas() throws {
        let sequence = try makeSequence()
        let backup = BackupMaker.makeBackup(of: sequence, appVersion: "1.0")
        let context = target.mainContext
        context.insert(Prompt(title: "Entwurf", content: "Schreibe einen Entwurf über {{Thema}}."))
        try context.save()

        let summary = BackupRestorer(modelContext: context).restore(backup)
        try context.save()

        #expect(summary.importedPrompts == 1)
        #expect(fetch(Prompt.self, in: target).count == 2)
        let restored = try #require(fetch(PromptSequence.self, in: target).first)
        #expect(restored.orderedSteps.compactMap(\.prompt?.title) == ["Entwurf", "Feinschliff", "Entwurf"])
    }

    @Test func importFilesRestoresZipArchives() throws {
        let sequence = try makeSequence()
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "Ablauf.zip")
        try BackupArchive.data(for: BackupMaker.makeBackup(of: sequence, appVersion: "1.0")).write(to: url)

        let defaults = UserDefaults(suiteName: "SequenceExportTests-\(UUID().uuidString)") ?? .standard
        let library = LibraryModel(modelContext: target.mainContext, defaults: defaults)
        library.importFiles(at: [url])

        #expect(fetch(PromptSequence.self, in: target).map(\.name) == ["Blogartikel"])
        #expect(fetch(Prompt.self, in: target).count == 2)
        #expect(library.alertMessage?.isEmpty == false)
    }

    @Test func fileNameIsSafe() {
        #expect(PromptFileCodec.safeBaseName("a/b:c?", fallback: "x") == "a-b-c-")
        #expect(PromptFileCodec.safeBaseName("..versteckt", fallback: "x") == "versteckt")
        #expect(PromptFileCodec.safeBaseName("  ", fallback: "Ablauf") == "Ablauf")
        #expect(PromptFileCodec.safeBaseName(String(repeating: "x", count: 150), fallback: "y").count == 100)
        #expect(!SequenceShareFile.fileName(for: "Teil 1/2").contains("/"))
    }
}
