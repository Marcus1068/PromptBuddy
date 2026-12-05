//
//  SchemaMigrationTests.swift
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

/// Makes sure the libraries people already have open with the versioned schema and keep all their data.
@MainActor
struct SchemaMigrationTests {
    @Test func theLatestVersionIsTheCurrentSchema() throws {
        let latest = try #require(PromptBuddyMigrationPlan.schemas.last)
        #expect(latest.versionIdentifier == SchemaV1.versionIdentifier)
        #expect(Schema(versionedSchema: latest) == PersistenceController.schema)
    }

    /// A store created before the schema was versioned, like every library in use today, opens with the plan.
    @Test func storesFromBeforeVersioningOpenWithAllTheirData() throws {
        let folder = URL.temporaryDirectory.appending(path: "SchemaMigrationTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "Library.store")

        try writeUnversionedLibrary(to: url)

        let configuration = ModelConfiguration(schema: PersistenceController.schema, url: url, cloudKitDatabase: .none)
        let container = try PersistenceController.makeContainer(configuration: configuration)
        let context = container.mainContext

        let prompt = try #require(try context.fetch(FetchDescriptor<Prompt>()).first)
        #expect(prompt.title == "Korrekturlesen")
        #expect(prompt.content == "Prüfe {{Text}}.")
        #expect(prompt.isFavorite)
        #expect(prompt.tags?.map(\.name) == ["Schreiben"])

        let sequence = try #require(try context.fetch(FetchDescriptor<PromptSequence>()).first)
        #expect(sequence.name == "Artikel")
        #expect(sequence.orderedSteps.map(\.prompt?.title) == ["Korrekturlesen"])
    }

    /// Writes a library the way the app did before it had a migration plan.
    private func writeUnversionedLibrary(to url: URL) throws {
        let schema = Schema([Prompt.self, PromptTag.self, PromptSequence.self, SequenceStep.self])
        let configuration = ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
        let container = try ModelContainer(for: schema, configurations: configuration)
        let context = ModelContext(container)

        let prompt = Prompt(title: "Korrekturlesen", content: "Prüfe {{Text}}.")
        prompt.isFavorite = true
        let tag = PromptTag(name: "Schreiben")
        let sequence = PromptSequence(name: "Artikel")
        let step = SequenceStep(position: 0)
        context.insert(prompt)
        context.insert(tag)
        context.insert(sequence)
        context.insert(step)
        prompt.tags = [tag]
        step.prompt = prompt
        step.sequence = sequence
        try context.save()
    }
}
