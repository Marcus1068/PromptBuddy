//
//  CodeBlockFormatter.swift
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

/// Wraps text in a fenced Markdown code block, ready to paste into a chat with an AI.
nonisolated enum CodeBlockFormatter {
    /// `content` between fences tagged with the language of `format`. The fence is longer than any run of
    /// backticks inside, so code that contains ``` itself stays in one block.
    static func codeBlock(_ content: String, format: PromptFormat) -> String {
        let fence = String(repeating: "`", count: max(3, longestBacktickRun(in: content) + 1))
        let body = content.hasSuffix("\n") ? String(content.dropLast()) : content
        return "\(fence)\(format.fenceLanguage)\n\(body)\n\(fence)"
    }

    private static func longestBacktickRun(in text: String) -> Int {
        var longest = 0
        var current = 0
        for character in text {
            current = character == "`" ? current + 1 : 0
            longest = max(longest, current)
        }
        return longest
    }
}
