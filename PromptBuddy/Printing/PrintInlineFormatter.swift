//
//  PrintInlineFormatter.swift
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

/// Splits one line of a prompt into pieces for printing: bold, italic, code and links are marked and their Markdown
/// characters left out. A link keeps its text with the address in parentheses, since it can't be clicked on paper.
/// Shared by the Mac printout and the HTML printout of iPhone and iPad.
nonisolated struct PrintInlineFormatter {
    /// The tokens of the whole prompt text. Their ranges are indices into that text.
    let tokens: [MarkdownToken]
    let highlightsPlaceholders: Bool

    private typealias Edit = (range: Range<String.Index>, replacement: String)
    private typealias Style = (range: Range<String.Index>, style: PrintInlineStyle)

    /// `text`, a part of a line of the prompt text, as pieces with their formatting.
    func runs(of text: Substring) -> [PrintInlineRun] {
        let (edits, styles) = formatting(of: text)

        var boundaries: Set<String.Index> = [text.startIndex, text.endIndex]
        for edit in edits {
            boundaries.formUnion([edit.range.lowerBound, edit.range.upperBound])
        }
        for style in styles {
            boundaries.formUnion([style.range.lowerBound, style.range.upperBound])
        }
        let points = boundaries.sorted()

        var runs: [PrintInlineRun] = []
        var skipsUntil = text.startIndex
        for (start, end) in zip(points, points.dropFirst()) where start >= skipsUntil {
            let active = Set(styles.filter { $0.range.contains(start) }.map(\.style))
            if let edit = edits.first(where: { $0.range.lowerBound == start }) {
                runs.append(PrintInlineRun(text: edit.replacement, styles: active))
                skipsUntil = edit.range.upperBound
            } else {
                runs.append(PrintInlineRun(text: String(text.base[start..<end]), styles: active))
            }
        }
        return merged(runs.filter { !$0.text.isEmpty })
    }

    /// Joins neighboring pieces with the same formatting, such as the " (" of a link and its address.
    private func merged(_ runs: [PrintInlineRun]) -> [PrintInlineRun] {
        var result: [PrintInlineRun] = []
        for run in runs {
            if let last = result.last, last.styles == run.styles {
                result[result.count - 1] = PrintInlineRun(text: last.text + run.text, styles: run.styles)
            } else {
                result.append(run)
            }
        }
        return result
    }

    /// The characters to leave out or replace, and the formatting, of the tokens within `text`.
    private func formatting(of text: Substring) -> (edits: [Edit], styles: [Style]) {
        var edits: [Edit] = []
        var styles: [Style] = []
        let base = text.base
        for token in tokens where token.range.lowerBound >= text.startIndex && token.range.upperBound <= text.endIndex {
            let range = token.range
            switch token.kind {
            case .bold:
                edits += markers(around: range, length: 2, in: base)
                styles.append((range, .bold))
            case .italic:
                edits += markers(around: range, length: 1, in: base)
                styles.append((range, .italic))
            case .inlineCode:
                edits += markers(around: range, length: 1, in: base)
                styles.append((range, .code))
            case .link:
                guard let middle = base[range].range(of: "](") else { continue }
                edits.append((range.lowerBound..<base.index(after: range.lowerBound), ""))
                edits.append((middle, " ("))
                styles.append((middle.lowerBound..<range.upperBound, .linkTarget))
            case .placeholder where highlightsPlaceholders:
                styles.append((range, .placeholder))
            default:
                break
            }
        }
        return (edits, styles)
    }

    /// Leaves out `length` characters at both ends of `range`, such as the `**` around bold text.
    private func markers(around range: Range<String.Index>, length: Int, in base: String) -> [Edit] {
        guard base.distance(from: range.lowerBound, to: range.upperBound) > 2 * length else { return [] }
        let opening = range.lowerBound..<base.index(range.lowerBound, offsetBy: length)
        let closing = base.index(range.upperBound, offsetBy: -length)..<range.upperBound
        return [(opening, ""), (closing, "")]
    }
}
