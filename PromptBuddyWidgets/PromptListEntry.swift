//
//  PromptListEntry.swift
//  PromptBuddyWidgets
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
