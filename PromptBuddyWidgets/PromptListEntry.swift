//
//  PromptListEntry.swift
//  PromptBuddyWidgets
//

import WidgetKit

/// What the prompts widget shows at one point in time.
struct PromptListEntry: TimelineEntry {
    let date: Date
    let source: WidgetPromptSource
    let tagName: String?
    let items: [WidgetPromptItem]
    /// The prompt that was just copied and gets a checkmark.
    let copiedPromptID: String?

    /// The same entry without the checkmark.
    func clearingCheckmark(at date: Date) -> PromptListEntry {
        PromptListEntry(date: date, source: source, tagName: tagName, items: items, copiedPromptID: nil)
    }

    static let preview = PromptListEntry(
        date: .now,
        source: .favorites,
        tagName: nil,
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
                hasPlaceholders: false, isFavorite: true, lastUsedAt: .now
            )
        ],
        copiedPromptID: nil
    )
}
