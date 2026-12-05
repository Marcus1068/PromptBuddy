//
//  PrintMarkdownPatterns.swift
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

/// The line patterns of Markdown that a printout formats. They are the same as the tokenizer uses for highlighting,
/// so the printout matches the editor.
nonisolated enum PrintMarkdownPatterns {
    static var heading: Regex<Substring> { #/#{1,6}(?:[ \t]+|$)/# }
    static var listMarker: Regex<Substring> { #/[ \t]*(?:[-*+]|\d{1,9}[.)])[ \t]/# }
    static var horizontalRule: Regex<Substring> {
        #/[ \t]*(?:(?:-[ \t]*){3,}|(?:\*[ \t]*){3,}|(?:_[ \t]*){3,})/#
    }

    /// Whether the line opens or closes a fenced code block.
    static func isCodeFence(_ indentedLine: Substring) -> Bool {
        indentedLine.hasPrefix("```") || indentedLine.hasPrefix("~~~")
    }

    /// The nesting level of a list item from the indentation of its marker, at most 6.
    static func listLevel(of marker: Substring) -> Int {
        let indentWidth = marker.prefix { $0 == " " || $0 == "\t" }.reduce(0) { $0 + ($1 == "\t" ? 4 : 1) }
        return min(indentWidth / 2, 6)
    }

    /// The printed symbol of a list marker: a bullet, or the number as written.
    static func listSymbol(of marker: Substring) -> String {
        let symbol = marker.trimmingCharacters(in: .whitespaces)
        return ["-", "*", "+"].contains(symbol) ? "•" : symbol
    }
}
