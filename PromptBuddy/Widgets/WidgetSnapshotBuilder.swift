//
//  WidgetSnapshotBuilder.swift
//  PromptBuddy
//

import Foundation

/// Chooses the prompts the widgets show: favorites first, by title, then the most recently used ones.
enum WidgetSnapshotBuilder {
    /// The most prompts a snapshot holds. A large widget shows eight.
    static let limit = 12

    static func snapshot(from prompts: [Prompt]) -> WidgetSnapshot {
        let favorites = prompts
            .filter(\.isFavorite)
            .sorted { $0.displayTitle.localizedStandardCompare($1.displayTitle) == .orderedAscending }
        let recent = prompts
            .filter { !$0.isFavorite && $0.lastUsedAt != nil }
            .sorted { ($0.lastUsedAt ?? .distantPast) > ($1.lastUsedAt ?? .distantPast) }

        let items = (favorites + recent)
            .prefix(limit)
            .compactMap(item(for:))
        return WidgetSnapshot(items: Array(items))
    }

    private static func item(for prompt: Prompt) -> WidgetPromptItem? {
        guard let id = PromptReference.string(for: prompt) else { return nil }
        return WidgetPromptItem(
            id: id,
            title: prompt.displayTitle,
            content: prompt.content,
            hasPlaceholders: !prompt.placeholders.isEmpty,
            isFavorite: prompt.isFavorite,
            lastUsedAt: prompt.lastUsedAt
        )
    }
}
