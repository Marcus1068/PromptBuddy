//
//  PromptFilter.swift
//  PromptBuddy
//

import Foundation
import SwiftData

/// Filters and sorts prompts for the list and the menu bar.
enum PromptFilter {
    /// Prompts that belong to `scope`, contain `searchText` and have every tag in `requiredTags`.
    static func filter(
        _ prompts: [Prompt],
        scope: SidebarItem?,
        searchText: String,
        requiredTags: [PromptTag] = []
    ) -> [Prompt] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let requiredIDs = Set(requiredTags.map(\.persistentModelID))

        return prompts.filter { prompt in
            guard matches(prompt, scope: scope) else { return false }
            if !query.isEmpty, !matchesSearch(prompt, query: query) { return false }
            if !requiredIDs.isEmpty {
                let tagIDs = Set((prompt.tags ?? []).map(\.persistentModelID))
                return requiredIDs.isSubset(of: tagIDs)
            }
            return true
        }
    }

    /// Whether a prompt belongs to a sidebar section.
    static func matches(_ prompt: Prompt, scope: SidebarItem?) -> Bool {
        switch scope {
        case .all, .sequence, nil:
            true
        case .favorites:
            prompt.isFavorite
        case .recentlyUsed:
            prompt.lastUsedAt != nil
        case .untagged:
            (prompt.tags ?? []).isEmpty
        case .tag(let id):
            (prompt.tags ?? []).contains { $0.persistentModelID == id }
        }
    }

    /// Whether the title, content or a tag name contains `query`.
    static func matchesSearch(_ prompt: Prompt, query: String) -> Bool {
        prompt.title.localizedStandardContains(query)
            || prompt.content.localizedStandardContains(query)
            || (prompt.tags ?? []).contains { $0.name.localizedStandardContains(query) }
    }

    /// Sorts prompts. Ties are broken by creation date, newest first.
    static func sorted(_ prompts: [Prompt], by order: PromptSortOrder, ascending: Bool) -> [Prompt] {
        prompts.sorted { lhs, rhs in
            let result = compare(lhs, rhs, by: order)
            if result == .orderedSame {
                return lhs.createdAt > rhs.createdAt
            }
            return ascending ? result == .orderedAscending : result == .orderedDescending
        }
    }

    /// The order for quick access in the menu bar: favorites first, then by last use, then by last edit.
    static func quickAccessOrder(_ prompts: [Prompt]) -> [Prompt] {
        prompts.sorted { lhs, rhs in
            if lhs.isFavorite != rhs.isFavorite { return lhs.isFavorite }
            let lhsUsed = lhs.lastUsedAt ?? .distantPast
            let rhsUsed = rhs.lastUsedAt ?? .distantPast
            if lhsUsed != rhsUsed { return lhsUsed > rhsUsed }
            return lhs.updatedAt > rhs.updatedAt
        }
    }

    private static func compare(_ lhs: Prompt, _ rhs: Prompt, by order: PromptSortOrder) -> ComparisonResult {
        switch order {
        case .title:
            lhs.displayTitle.localizedStandardCompare(rhs.displayTitle)
        case .updated:
            compareValues(lhs.updatedAt, rhs.updatedAt)
        case .created:
            compareValues(lhs.createdAt, rhs.createdAt)
        case .lastUsed:
            compareValues(lhs.lastUsedAt ?? .distantPast, rhs.lastUsedAt ?? .distantPast)
        case .useCount:
            compareValues(lhs.useCount, rhs.useCount)
        }
    }

    private static func compareValues<Value: Comparable>(_ lhs: Value, _ rhs: Value) -> ComparisonResult {
        if lhs < rhs { return .orderedAscending }
        if lhs > rhs { return .orderedDescending }
        return .orderedSame
    }
}
