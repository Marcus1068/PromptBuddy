//
//  WidgetSnapshotBuilder.swift
//  PromptBuddy
//

import Foundation

/// Builds the snapshot the widgets read. It holds the prompts the widgets can show or offer in their settings:
/// favorites by title first, then the most recently used ones, then the rest by title.
enum WidgetSnapshotBuilder {
    /// The most prompts a snapshot holds, so it stays small for the widget extensions.
    static let limit = 500

    static func snapshot(from prompts: [Prompt]) -> WidgetSnapshot {
        let favorites = prompts
            .filter(\.isFavorite)
            .sorted(by: titleOrder)
        let recent = prompts
            .filter { !$0.isFavorite && $0.lastUsedAt != nil }
            .sorted { ($0.lastUsedAt ?? .distantPast) > ($1.lastUsedAt ?? .distantPast) }
        let others = prompts
            .filter { !$0.isFavorite && $0.lastUsedAt == nil }
            .sorted(by: titleOrder)

        let items = (favorites + recent + others)
            .compactMap(item(for:))
            .prefix(limit)
        return WidgetSnapshot(items: Array(items))
    }

    private static func titleOrder(_ lhs: Prompt, _ rhs: Prompt) -> Bool {
        lhs.displayTitle.localizedStandardCompare(rhs.displayTitle) == .orderedAscending
    }

    /// The widget item of a prompt; `nil` for a prompt that has no `uuid` yet.
    private static func item(for prompt: Prompt) -> WidgetPromptItem? {
        guard let uuid = prompt.uuid else { return nil }
        return WidgetPromptItem(
            id: uuid.uuidString,
            title: prompt.displayTitle,
            content: prompt.content,
            hasPlaceholders: !prompt.placeholders.isEmpty,
            isFavorite: prompt.isFavorite,
            lastUsedAt: prompt.lastUsedAt,
            tags: prompt.sortedTags.map(\.name)
        )
    }
}
