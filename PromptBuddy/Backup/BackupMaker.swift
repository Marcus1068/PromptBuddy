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

/// Collects all prompts, tags and sequences of a library into a `LibraryBackup`.
enum BackupMaker {
    static func makeBackup(from modelContext: ModelContext, appVersion: String, date: Date = .now) -> LibraryBackup {
        let prompts = (try? modelContext.fetch(FetchDescriptor<Prompt>(sortBy: [SortDescriptor(\.createdAt)]))) ?? []
        let tags = (try? modelContext.fetch(FetchDescriptor<PromptTag>(sortBy: [SortDescriptor(\.name)]))) ?? []
        let sequences = (try? modelContext.fetch(
            FetchDescriptor<PromptSequence>(sortBy: [SortDescriptor(\.createdAt)])
        )) ?? []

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
