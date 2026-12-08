//
//  CodeLines.swift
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

/// Line arithmetic for the code view and the status bar.
///
/// Every kind of line break counts, not only `\n`: pasted text can bring `\r\n` (one `Character` in Swift) or
/// the Unicode line separator.
nonisolated enum CodeLines {
    /// The number of lines in `text`. An empty text has one line, as in every editor.
    static func count(in text: String) -> Int {
        text.count(where: \.isNewline) + 1
    }

    /// The 1-based line that `index` lies on.
    static func line(at index: AttributedString.Index, in text: AttributedString) -> Int {
        text.characters[..<index].count(where: \.isNewline) + 1
    }

    /// `text` split at line breaks, keeping the attributes. A trailing line break yields an empty last line.
    static func lines(of text: AttributedString) -> [AttributedString] {
        text.characters.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).map { line in
            AttributedString(text[line.startIndex..<line.endIndex])
        }
    }
}
