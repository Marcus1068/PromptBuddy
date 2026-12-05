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
        #expect(latest.versionIdentifier == SchemaV2.versionIdentifier)
        #expect(Schema(versionedSchema: latest) == PersistenceController.schema)
    }

    /// A store created before the schema was versioned opens with the plan.
    @Test func storesFromBeforeVersioningOpenWithAllTheirData() throws {
        try openOldLibrary(schema: Schema([
            SchemaV1.Prompt.self, SchemaV1.PromptTag.self, SchemaV1.PromptSequence.self, SchemaV1.SequenceStep.self
        ]))
    }

    /// A store of version 1 moves to version 2: nothing is in the trash and there are no earlier versions yet.
    @Test func versionOneStoresMoveToVersionTwo() throws {
        try openOldLibrary(schema: Schema(versionedSchema: SchemaV1.self))
    }

    private func openOldLibrary(schema: Schema) throws {
        let folder = URL.temporaryDirectory.appending(path: "SchemaMigrationTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "Library.store")

        try writeVersionOneLibrary(to: url, schema: schema)

        let configuration = ModelConfiguration(schema: PersistenceController.schema, url: url, cloudKitDatabase: .none)
        let container = try PersistenceController.makeContainer(configuration: configuration)
        let context = container.mainContext

        let prompt = try #require(try context.fetch(FetchDescriptor<Prompt>()).first)
        #expect(prompt.title == "Korrekturlesen")
        #expect(prompt.content == "Prüfe {{Text}}.")
        #expect(prompt.isFavorite)
        #expect(prompt.tags?.map(\.name) == ["Schreiben"])
        #expect(!prompt.isTrashed)
        #expect(prompt.sortedRevisions.isEmpty)

        let sequence = try #require(try context.fetch(FetchDescriptor<PromptSequence>()).first)
        #expect(sequence.name == "Artikel")
        #expect(sequence.orderedSteps.map(\.prompt?.title) == ["Korrekturlesen"])
    }

    /// Writes a library with the version 1 models, without the migration plan.
    private func writeVersionOneLibrary(to url: URL, schema: Schema) throws {
        let configuration = ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
        let container = try ModelContainer(for: schema, configurations: configuration)
        let context = ModelContext(container)

        let prompt = SchemaV1.Prompt(title: "Korrekturlesen", content: "Prüfe {{Text}}.")
        prompt.isFavorite = true
        let tag = SchemaV1.PromptTag(name: "Schreiben")
        let sequence = SchemaV1.PromptSequence(name: "Artikel")
        let step = SchemaV1.SequenceStep(position: 0)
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
