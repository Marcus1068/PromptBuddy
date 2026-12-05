//
//  PrintInlineRenderer.swift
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

#if os(macOS)
import AppKit

/// Sets one line of a prompt for printing with the formatting of ``PrintInlineFormatter``.
@MainActor
struct PrintInlineRenderer {
    /// The tokens of the whole prompt text. Their ranges are indices into that text.
    let tokens: [MarkdownToken]
    let highlightsPlaceholders: Bool

    /// `text`, a part of a line of the prompt text, set in `font` and `color`.
    func render(_ text: Substring, font: NSFont, color: NSColor = PrintStyle.textColor) -> NSAttributedString {
        let formatter = PrintInlineFormatter(tokens: tokens, highlightsPlaceholders: highlightsPlaceholders)
        let result = NSMutableAttributedString()
        for run in formatter.runs(of: text) {
            result.append(NSAttributedString(
                string: run.text,
                attributes: attributes(for: run.styles, font: font, color: color)
            ))
        }
        return result
    }

    private func attributes(
        for active: Set<PrintInlineStyle>,
        font: NSFont,
        color: NSColor
    ) -> [NSAttributedString.Key: Any] {
        var traits: NSFontDescriptor.SymbolicTraits = []
        if active.contains(.bold) || active.contains(.placeholder) { traits.insert(.bold) }
        if active.contains(.italic) { traits.insert(.italic) }
        let baseFont = active.contains(.code) ? PrintStyle.codeFont(matching: font) : font

        var attributes: [NSAttributedString.Key: Any] = [
            .font: PrintStyle.font(baseFont, adding: traits),
            .foregroundColor: active.contains(.linkTarget) ? PrintStyle.secondaryColor : color
        ]
        if active.contains(.placeholder) {
            attributes[.backgroundColor] = PrintStyle.placeholderBackground
        } else if active.contains(.code) {
            attributes[.backgroundColor] = PrintStyle.codeBackground
        }
        return attributes
    }
}
#endif
