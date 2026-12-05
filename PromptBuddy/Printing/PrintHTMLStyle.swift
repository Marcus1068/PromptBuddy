//
//  PrintHTMLStyle.swift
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

/// The style sheet of the HTML printout on iPhone and iPad, and HTML escaping. Sizes and colors match the Mac
/// printout: fixed point sizes for paper, dark text on white.
nonisolated enum PrintHTMLStyle {
    static let styleSheet = """
        body { font-family: -apple-system, "Helvetica Neue", sans-serif; font-size: 11pt; color: #000; margin: 0; }
        p { margin: 0 0 4pt; white-space: pre-wrap; }
        .title { font-size: 20pt; font-weight: bold; margin: 0 0 4pt; }
        .details { font-size: 9pt; color: #666; margin: 0 0 8pt; }
        .notes { margin: 0 0 6pt; white-space: pre-wrap; }
        hr { border: 0; border-top: 0.5pt solid #bfbfbf; margin: 0 0 10pt; }
        .step { font-size: 15pt; font-weight: bold; margin: 18pt 0 4pt; }
        .step.first { margin-top: 0; }
        .note { font-style: italic; color: #666; margin: 0 0 6pt; white-space: pre-wrap; }
        .heading { font-weight: bold; margin: 8pt 0 4pt; }
        .h1 { font-size: 17pt; } .h2 { font-size: 15pt; } .h3 { font-size: 13pt; } .h4 { font-size: 12pt; }
        blockquote { margin: 0 0 2pt; padding-left: 8pt; border-left: 2pt solid #bfbfbf; color: #666; \
        white-space: pre-wrap; }
        .item { margin: 0 0 2pt; padding-left: 18pt; text-indent: -18pt; white-space: pre-wrap; }
        .bullet { display: inline-block; width: 18pt; text-indent: 0; }
        pre { font-family: ui-monospace, Menlo, monospace; font-size: 10pt; background: #f2f2f2; \
        border: 0.5pt solid #bfbfbf; padding: 6pt; margin: 4pt 0 6pt; white-space: pre-wrap; }
        code { font-family: ui-monospace, Menlo, monospace; font-size: 90%; background: #f2f2f2; }
        .placeholder { font-weight: bold; background: #ffedb3; }
        .link-target { color: #666; }
        """

    /// `text` with the characters that have a meaning in HTML replaced.
    static func escape(_ text: some StringProtocol) -> String {
        var result = ""
        for character in text {
            switch character {
            case "&": result += "&amp;"
            case "<": result += "&lt;"
            case ">": result += "&gt;"
            case "\"": result += "&quot;"
            default: result.append(character)
            }
        }
        return result
    }
}
