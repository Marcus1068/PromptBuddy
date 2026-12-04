//
//  SinglePromptEntry.swift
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
