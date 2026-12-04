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
                id: "1",
                title: String(localized: "Code-Review", comment: "Example prompt title in the widget gallery."),
                content: String(localized: "Prüfe den Code.", comment: "Example prompt text in the widget gallery."),
                hasPlaceholders: false, isFavorite: true, lastUsedAt: nil
            ),
            WidgetPromptItem(
                id: "2",
                title: String(localized: "Server aufsetzen", comment: "Example prompt title in the widget gallery."),
                content: String(
                    localized: "Installiere <Version>.",
                    comment: "Example prompt text in the widget gallery. Keep the <placeholder>."
                ),
                hasPlaceholders: true, isFavorite: true, lastUsedAt: nil
            ),
            WidgetPromptItem(
                id: "3",
                title: String(localized: "Zusammenfassen", comment: "Example prompt title in the widget gallery."),
                content: String(localized: "Fasse zusammen.", comment: "Example prompt text in the widget gallery."),
                hasPlaceholders: false, isFavorite: true, lastUsedAt: .now
            )
        ],
        copiedPromptID: nil
    )
}
