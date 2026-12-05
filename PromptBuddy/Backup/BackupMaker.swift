//
//  BackupMaker.swift
//  PromptBuddy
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
import SwiftData

/// Collects prompts, tags and sequences into a `LibraryBackup`: the whole library, or a single sequence to share.
enum BackupMaker {
    /// The whole library.
    static func makeBackup(from modelContext: ModelContext, appVersion: String, date: Date = .now) -> LibraryBackup {
        let promptDescriptor = FetchDescriptor<Prompt>(
            predicate: Prompt.inLibrary,
            sortBy: [SortDescriptor(\.createdAt)]
        )
        let prompts = (try? modelContext.fetch(promptDescriptor)) ?? []
        let tags = (try? modelContext.fetch(FetchDescriptor<PromptTag>(sortBy: [SortDescriptor(\.name)]))) ?? []
        let sequences = (try? modelContext.fetch(
            FetchDescriptor<PromptSequence>(sortBy: [SortDescriptor(\.createdAt)])
        )) ?? []
        return makeBackup(prompts: prompts, tags: tags, sequences: sequences, appVersion: appVersion, date: date)
    }

    /// One sequence with the prompts of its steps and their tags, for exporting or sharing it. A prompt used in
    /// several steps is included once.
    static func makeBackup(of sequence: PromptSequence, appVersion: String, date: Date = .now) -> LibraryBackup {
        var included = Set<PersistentIdentifier>()
        let prompts = sequence.orderedSteps
            .compactMap(\.prompt)
            .filter { $0.modelContext != nil && included.insert($0.persistentModelID).inserted }

        var tagIDs = Set<PersistentIdentifier>()
        let tags = prompts
            .flatMap(\.sortedTags)
            .filter { tagIDs.insert($0.persistentModelID).inserted }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }

        return makeBackup(prompts: prompts, tags: tags, sequences: [sequence], appVersion: appVersion, date: date)
    }

    private static func makeBackup(
        prompts: [Prompt],
        tags: [PromptTag],
        sequences: [PromptSequence],
        appVersion: String,
        date: Date
    ) -> LibraryBackup {
        var ids: [PersistentIdentifier: UUID] = [:]
        let backupPrompts = prompts.map { prompt in
            let id = UUID()
            ids[prompt.persistentModelID] = id
            return BackupPrompt(
                id: id,
                title: prompt.title,
                content: prompt.content,
                format: prompt.format,
                isFavorite: prompt.isFavorite,
                useCount: prompt.useCount,
                createdAt: prompt.createdAt,
                updatedAt: prompt.updatedAt,
                lastUsedAt: prompt.lastUsedAt,
                tags: prompt.sortedTags.map(\.name)
            )
        }

        let backupSequences = sequences.map { sequence in
            BackupSequence(
                name: sequence.name,
                notes: sequence.notes,
                createdAt: sequence.createdAt,
                updatedAt: sequence.updatedAt,
                steps: sequence.orderedSteps.compactMap { step in
                    guard let prompt = step.prompt, let id = ids[prompt.persistentModelID] else { return nil }
                    return BackupStep(promptID: id, note: step.note)
                }
            )
        }

        return LibraryBackup(
            createdAt: date,
            appVersion: appVersion,
            tags: tags.map { BackupTag(name: $0.name, color: $0.colorRawValue, createdAt: $0.createdAt) },
            prompts: backupPrompts,
            sequences: backupSequences
        )
    }
}
