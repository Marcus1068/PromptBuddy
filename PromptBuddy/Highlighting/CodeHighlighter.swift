//
//  CodeHighlighter.swift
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

/// Turns `CodeTokenizer` tokens into attributes for the editor, using the colors of the current theme.
enum CodeHighlighter {
    /// Colors the tokens of `language` in `text`. The base font must already be set.
    static func apply(to text: inout AttributedString, language: CodeLanguage, style: HighlightStyle) {
        let string = String(text.characters)
        for token in CodeTokenizer.tokens(in: string, language: language) {
            guard let range = Range<AttributedString.Index>(token.range, in: text) else { continue }
            text[range].mergeAttributes(attributes(for: token.kind, palette: style.palette))
        }
    }

    /// The font for source code: always monospaced, whatever the Markdown setting is.
    static let font: Font = .body.monospaced()

    private static func attributes(for kind: CodeToken.Kind, palette: ThemePalette) -> AttributeContainer {
        var container = AttributeContainer()
        switch kind {
        case .keyword, .tag:
            container.foregroundColor = palette.heading
            container.font = font.bold()
        case .type:
            container.foregroundColor = palette.link
        case .literal, .number:
            container.foregroundColor = palette.listMarker
        case .string:
            container.foregroundColor = palette.inlineCode
        case .comment:
            container.foregroundColor = .secondary
            container.font = font.italic()
        case .attribute, .variable:
            container.foregroundColor = palette.placeholder
        case .property:
            container.foregroundColor = palette.codeBlock
        }
        return container
    }
}
