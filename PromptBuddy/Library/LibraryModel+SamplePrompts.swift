//
//  LibraryModel+SamplePrompts.swift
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

/// The sample prompts of a new library.
extension LibraryModel {
    private static let samplePromptsCheckedKey = "library.samplePromptsChecked"

    /// Adds the sample prompts once, and only to an empty library. Existing users who update keep their library
    /// as it is, and deleted samples don't come back on the next launch.
    func installSamplePromptsIfNeeded() {
        guard !defaults.bool(forKey: Self.samplePromptsCheckedKey) else { return }
        defaults.set(true, forKey: Self.samplePromptsCheckedKey)
        guard libraryIsEmpty() else { return }
        installSamplePrompts()
    }

    /// Inserts the sample prompts with their tags.
    func installSamplePrompts(_ samples: [SamplePrompt] = SamplePrompt.all) {
        let store = tagStore
        for (index, sample) in samples.enumerated() {
            let prompt = Prompt(title: sample.title, content: sample.content, format: sample.format)
            prompt.uuid = sample.id
            prompt.isFavorite = sample.isFavorite
            // A second apart, so "last edited" sorting shows them in the intended order.
            let date = Date.now.addingTimeInterval(-Double(index))
            prompt.createdAt = date
            prompt.updatedAt = date
            modelContext.insert(prompt)

            if let tag = store.tag(named: sample.tagName) {
                if tag.promptCount == 0 { tag.color = sample.tagColor }
                store.add(tag, to: prompt)
            }
        }
        save()
    }

    /// Two devices that start without a network both add the samples, and iCloud then syncs both copies.
    /// Keeps the most recently edited copy of each sample and deletes the others.
    func removeDuplicateSamplePrompts() {
        let sampleIDs = SamplePrompt.identifiers
        let samples = ((try? modelContext.fetch(FetchDescriptor<Prompt>())) ?? []).filter { prompt in
            prompt.uuid.map(sampleIDs.contains) ?? false
        }
        let copies = Dictionary(grouping: samples) { $0.uuid }
        var removed = false
        for group in copies.values where group.count > 1 {
            let newestFirst = group.sorted { $0.updatedAt > $1.updatedAt }
            for duplicate in newestFirst.dropFirst() {
                delete(duplicate)
                removed = true
            }
        }
        if removed { save() }
    }

    private func libraryIsEmpty() -> Bool {
        let count = (try? modelContext.fetchCount(FetchDescriptor<Prompt>())) ?? 0
        return count == 0
    }
}
