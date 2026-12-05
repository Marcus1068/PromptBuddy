//
//  PrintablePrompt.swift
//  PromptBuddy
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

import Foundation

/// What gets printed of a prompt. A copy of the stored values, so a print preview can lay the text out again
/// while the user changes options, without touching the library.
nonisolated struct PrintablePrompt: Equatable, Sendable {
    var title: String
    var content: String
    var format: PromptFormat
    var tagNames: [String]
    var updatedAt: Date
}

extension PrintablePrompt {
    /// The printable values of a stored prompt.
    @MainActor
    init(_ prompt: Prompt) {
        self.init(
            title: prompt.displayTitle,
            content: prompt.expandedContent,
            format: prompt.format,
            tagNames: prompt.sortedTags.map(\.name),
            updatedAt: prompt.updatedAt
        )
    }
}

extension PrintablePrompt {
    /// The details printed below the title: tags, format and date of the last change.
    nonisolated var details: String {
        var parts: [String] = []
        if !tagNames.isEmpty {
            parts.append(tagNames.joined(separator: ", "))
        }
        parts.append(format.displayName)
        let date = updatedAt.formatted(date: .long, time: .omitted)
        parts.append(String(localized: "Geändert am \(date)"))
        return parts.joined(separator: " · ")
    }
}
