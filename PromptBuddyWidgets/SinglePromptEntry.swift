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
    /// Whether the chosen prompt was deleted, so the widget asks for another one.
    var isPromptDeleted = false

    /// The same entry without the checkmark.
    func clearingCheckmark(at date: Date) -> SinglePromptEntry {
        SinglePromptEntry(date: date, item: item, isCopied: false, isPromptDeleted: isPromptDeleted)
    }

    static let preview = SinglePromptEntry(
        date: .now,
        item: WidgetPromptItem(
            id: "1",
            title: String(localized: "Code-Review", comment: "Example prompt title in the widget gallery."),
            content: String(
                localized: "Prüfe den folgenden Code auf Fehler, Lesbarkeit und Tests.",
                comment: "Example prompt text in the widget gallery."
            ),
            hasPlaceholders: false, isFavorite: true, lastUsedAt: nil
        ),
        isCopied: false
    )
}
