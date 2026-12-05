//
//  BackupRestorer.swift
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

/// Adds the contents of a backup to a library without creating duplicates.
///
/// - A prompt is a duplicate if a prompt with the same title and text exists.
/// - A tag is matched by name, ignoring case and accents, like everywhere else in the app.
/// - A sequence is a duplicate if one with the same name and the same prompts in the same order exists.
///
/// Sequences in the backup can point to prompts that were skipped as duplicates; their steps then use the
/// prompts already in the library. Nothing existing is changed or deleted. The caller saves the context.
struct BackupRestorer {
    let modelContext: ModelContext

    func restore(_ backup: LibraryBackup) -> BackupRestoreSummary {
        var summary = BackupRestoreSummary()
        let tagStore = TagStore(modelContext: modelContext)
        let tagCountBefore = tagStore.allTags().count

        restoreTags(backup.tags, using: tagStore)
        let promptsByID = restorePrompts(backup.prompts, using: tagStore, summary: &summary)
        restoreSequences(backup.sequences, prompts: promptsByID, summary: &summary)

        summary.importedTags = max(tagStore.allTags().count - tagCountBefore, 0)
        return summary
    }

    // MARK: - Steps

    /// Creates the tags that don't exist yet, keeping their color from the backup.
    private func restoreTags(_ tags: [BackupTag], using tagStore: TagStore) {
        var knownKeys = Set(tagStore.allTags().map(\.normalizedKey))
        for backupTag in tags {
            let key = TagNameNormalizer.key(for: backupTag.name)
            guard !key.isEmpty, !knownKeys.contains(key),
                  let tag = tagStore.tag(named: backupTag.name) else { continue }
            tag.colorRawValue = TagColor(rawValue: backupTag.color)?.rawValue ?? tag.colorRawValue
            tag.createdAt = backupTag.createdAt
            knownKeys.insert(key)
        }
    }

    /// Inserts new prompts and maps every backup prompt, new or duplicate, to a prompt in the library.
    private func restorePrompts(
        _ prompts: [BackupPrompt],
        using tagStore: TagStore,
        summary: inout BackupRestoreSummary
    ) -> [UUID: Prompt] {
        let existing = (try? modelContext.fetch(FetchDescriptor<Prompt>(predicate: Prompt.inLibrary))) ?? []
        var byKey: [String: Prompt] = [:]
        for prompt in existing {
            byKey[Self.duplicateKey(for: prompt)] = byKey[Self.duplicateKey(for: prompt)] ?? prompt
        }

        var byID: [UUID: Prompt] = [:]
        for backupPrompt in prompts {
            let key = backupPrompt.duplicateKey
            if let match = byKey[key] {
                byID[backupPrompt.id] = match
                summary.skippedPrompts += 1
                continue
            }

            let prompt = Prompt(title: backupPrompt.title, content: backupPrompt.content, format: backupPrompt.format)
            prompt.isFavorite = backupPrompt.isFavorite
            prompt.useCount = backupPrompt.useCount
            prompt.createdAt = backupPrompt.createdAt
            prompt.updatedAt = backupPrompt.updatedAt
            prompt.lastUsedAt = backupPrompt.lastUsedAt
            modelContext.insert(prompt)
            for name in backupPrompt.tags {
                if let tag = tagStore.tag(named: name) {
                    tagStore.add(tag, to: prompt)
                }
            }

            byKey[key] = prompt
            byID[backupPrompt.id] = prompt
            summary.importedPrompts += 1
        }
        return byID
    }

    /// Inserts sequences that don't exist yet, with their steps in the original order.
    private func restoreSequences(
        _ sequences: [BackupSequence],
        prompts: [UUID: Prompt],
        summary: inout BackupRestoreSummary
    ) {
        let existing = (try? modelContext.fetch(FetchDescriptor<PromptSequence>())) ?? []
        var knownKeys = Set(existing.map { sequence in
            Self.duplicateKey(name: sequence.name, prompts: sequence.orderedSteps.compactMap(\.prompt))
        })

        for backupSequence in sequences {
            let steps = backupSequence.steps.compactMap { step in prompts[step.promptID].map { (step, $0) } }
            let key = Self.duplicateKey(name: backupSequence.name, prompts: steps.map(\.1))
            guard knownKeys.insert(key).inserted else {
                summary.skippedSequences += 1
                continue
            }

            let sequence = PromptSequence(name: backupSequence.name, notes: backupSequence.notes)
            sequence.createdAt = backupSequence.createdAt
            sequence.updatedAt = backupSequence.updatedAt
            modelContext.insert(sequence)
            for (position, (backupStep, prompt)) in steps.enumerated() {
                let step = SequenceStep(position: position)
                step.note = backupStep.note
                modelContext.insert(step)
                step.prompt = prompt
                step.sequence = sequence
            }
            summary.importedSequences += 1
        }
    }

    // MARK: - Duplicate detection

    private static func duplicateKey(for prompt: Prompt) -> String {
        BackupPrompt.duplicateKey(title: prompt.title, content: prompt.content)
    }

    private static func duplicateKey(name: String, prompts: [Prompt]) -> String {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return ([name] + prompts.map(duplicateKey(for:))).joined(separator: "\u{1E}")
    }
}
