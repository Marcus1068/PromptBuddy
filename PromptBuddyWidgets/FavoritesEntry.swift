//
//  FavoritesEntry.swift
//  PromptBuddyWidgets
//

import WidgetKit

/// What the favorites widget shows at one point in time.
struct FavoritesEntry: TimelineEntry {
    let date: Date
    let items: [WidgetPromptItem]
    /// The prompt that was just copied and gets a checkmark.
    let copiedPromptID: String?

    static let preview = FavoritesEntry(
        date: .now,
        items: [
            WidgetPromptItem(
                id: "1", title: "Code Review", content: "Prüfe den Code.",
                hasPlaceholders: false, isFavorite: true, lastUsedAt: nil
            ),
            WidgetPromptItem(
                id: "2", title: "Server aufsetzen", content: "Installiere <Version>.",
                hasPlaceholders: true, isFavorite: true, lastUsedAt: nil
            ),
            WidgetPromptItem(
                id: "3", title: "Zusammenfassen", content: "Fasse zusammen.",
                hasPlaceholders: false, isFavorite: false, lastUsedAt: .now
            )
        ],
        copiedPromptID: nil
    )
}
