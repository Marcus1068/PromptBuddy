//
//  BackupMaker.swift
//  PromptBuddy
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
