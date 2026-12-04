//
//  SinglePromptEntry.swift
//  PromptBuddyWidgets
//

import WidgetKit

/// What the single prompt widget shows at one point in time.
struct SinglePromptEntry: TimelineEntry {
    let date: Date
    /// The chosen prompt, or `nil` if none is chosen or it no longer exists.
    let item: WidgetPromptItem?
    let isCopied: Bool

    /// The same entry without the checkmark.
    func clearingCheckmark(at date: Date) -> SinglePromptEntry {
        SinglePromptEntry(date: date, item: item, isCopied: false)
    }

    static let preview = SinglePromptEntry(
        date: .now,
        item: WidgetPromptItem(
            id: "1", title: "Code Review",
            content: "Prüfe den folgenden Code auf Fehler, Lesbarkeit und Tests.",
            hasPlaceholders: false, isFavorite: true, lastUsedAt: nil
        ),
        isCopied: false
    )
}
