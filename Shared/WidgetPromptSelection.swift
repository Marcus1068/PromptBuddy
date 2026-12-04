//
//  WidgetPromptSelection.swift
//  PromptBuddy
//

import Foundation

/// Chooses the prompts a list widget shows from the snapshot.
nonisolated enum WidgetPromptSelection {
    static func items(from items: [WidgetPromptItem], source: WidgetPromptSource, tag: String?) -> [WidgetPromptItem] {
        switch source {
        case .favorites:
            return byTitle(items.filter(\.isFavorite))
        case .recentlyUsed:
            return items
                .filter { $0.lastUsedAt != nil }
                .sorted { ($0.lastUsedAt ?? .distantPast) > ($1.lastUsedAt ?? .distantPast) }
        case .tag:
            guard let tag else { return [] }
            return byTitle(items.filter { $0.tags.contains(tag) })
        }
    }

    /// All tag names in the snapshot, sorted.
    static func tags(in items: [WidgetPromptItem]) -> [String] {
        Set(items.flatMap(\.tags)).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    private static func byTitle(_ items: [WidgetPromptItem]) -> [WidgetPromptItem] {
        items.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }
}
