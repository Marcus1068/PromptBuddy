//
//  SearchHighlighter.swift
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

import SwiftUI

/// Marks the places where the search query occurs with a yellow background, like a highlighter pen.
enum SearchHighlighter {
    /// The background of a match. Transparent enough to keep the text readable in light and dark mode.
    static let markerColor = Color.yellow.opacity(0.45)

    /// `string` with every occurrence of `query` marked.
    static func highlighted(_ string: String, query: String) -> AttributedString {
        var text = AttributedString(string)
        apply(to: &text, query: query)
        return text
    }

    /// Marks every occurrence of `query` in `text`. Only attributes change, never characters.
    static func apply(to text: inout AttributedString, query: String) {
        let string = String(text.characters)
        for range in SearchMatch.ranges(of: query, in: string) {
            guard let attributedRange = Range<AttributedString.Index>(range, in: text) else { continue }
            text[attributedRange].backgroundColor = markerColor
        }
    }
}
