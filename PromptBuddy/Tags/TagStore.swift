//
//  TagStore.swift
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

/// Creates, assigns, renames and merges tags.
///
/// CloudKit doesn't allow unique constraints, so two devices can create the
/// same tag at the same time. `mergeDuplicates()` folds those back into one.
struct TagStore {
    let modelContext: ModelContext

    /// All tags in the store, including unsaved ones.
    func allTags() -> [PromptTag] {
        (try? modelContext.fetch(FetchDescriptor<PromptTag>())) ?? []
    }

    /// Returns the existing tag with this name (ignoring case and accents), or creates a new one.
    /// Returns `nil` if the name is empty after normalization.
    func tag(named rawName: String) -> PromptTag? {
        let name = TagNameNormalizer.normalize(rawName)
        guard !name.isEmpty else { return nil }

        let key = TagNameNormalizer.key(for: name)
        if let existing = allTags().first(where: { $0.normalizedKey == key }) {
            return existing
        }

        let tag = PromptTag(name: name, color: TagColor.suggested(for: key))
        modelContext.insert(tag)
        return tag
    }

    /// The tags from `tags` that `prompt` doesn't have yet, filtered by `query`, most used first.
    static func unassigned(_ tags: [PromptTag], for prompt: Prompt, matching query: String = "") -> [PromptTag] {
        let assigned = Set((prompt.tags ?? []).map(\.persistentModelID))
        let query = TagNameNormalizer.normalize(query)
        return tags
            .filter { !assigned.contains($0.persistentModelID) }
            .filter { query.isEmpty || $0.name.localizedStandardContains(query) }
            .sorted {
                $0.promptCount != $1.promptCount
                    ? $0.promptCount > $1.promptCount
                    : $0.name.localizedStandardCompare($1.name) == .orderedAscending
            }
    }

    /// Adds a tag to a prompt unless the prompt already has it.
    func add(_ tag: PromptTag, to prompt: Prompt) {
        var tags = prompt.tags ?? []
        guard !tags.contains(tag) else { return }
        tags.append(tag)
        prompt.tags = tags
    }

    /// Removes a tag from a prompt.
    func remove(_ tag: PromptTag, from prompt: Prompt) {
        prompt.tags = (prompt.tags ?? []).filter { $0 != tag }
    }

    /// Renames a tag. If another tag already has the new name, the two are merged.
    /// - Returns: The tag that holds the prompts afterwards.
    @discardableResult
    func rename(_ tag: PromptTag, to rawName: String) -> PromptTag {
        let name = TagNameNormalizer.normalize(rawName)
        guard !name.isEmpty else { return tag }

        let key = TagNameNormalizer.key(for: name)
        if let existing = allTags().first(where: { $0 != tag && $0.normalizedKey == key }) {
            merge(tag, into: existing)
            return existing
        }

        tag.name = name
        return tag
    }

    /// Moves all prompts from `source` to `target` and deletes `source`.
    func merge(_ source: PromptTag, into target: PromptTag) {
        guard source != target else { return }
        for prompt in source.prompts ?? [] {
            remove(source, from: prompt)
            add(target, to: prompt)
        }
        modelContext.delete(source)
    }

    /// Merges tags whose names only differ in case or accents. The oldest tag is kept.
    /// - Returns: The number of tags that were removed.
    @discardableResult
    func mergeDuplicates() -> Int {
        let groups = Dictionary(grouping: allTags(), by: \.normalizedKey)
        var removed = 0
        for group in groups.values where group.count > 1 {
            let sorted = group.sorted { $0.createdAt < $1.createdAt }
            guard let keeper = sorted.first else { continue }
            for duplicate in sorted.dropFirst() {
                merge(duplicate, into: keeper)
                removed += 1
            }
        }
        return removed
    }
}
