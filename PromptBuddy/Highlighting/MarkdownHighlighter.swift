//
//  MarkdownHighlighter.swift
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

/// Turns `MarkdownTokenizer` tokens into attributes for the editor, using the colors of the current theme.
/// Source code formats are handed on to `CodeHighlighter`.
enum MarkdownHighlighter {
    /// A new highlighted attributed string for `string`.
    static func highlighted(
        _ string: String,
        format: PromptFormat,
        style: HighlightStyle = .standard
    ) -> AttributedString {
        var text = AttributedString(string)
        apply(to: &text, format: format, style: style)
        return text
    }

    /// Resets all attributes in `text` and applies the highlighting. Only attributes change, never characters.
    static func apply(to text: inout AttributedString, format: PromptFormat, style: HighlightStyle = .standard) {
        let string = String(text.characters)
        text[text.startIndex..<text.endIndex].setAttributes(baseAttributes(for: format, style: style))
        guard style.isEnabled else { return }

        if let language = format.codeLanguage {
            CodeHighlighter.apply(to: &text, language: language, style: style)
            return
        }

        let tokens = MarkdownTokenizer.tokens(
            in: string,
            format: format,
            recognizesAngleBrackets: style.recognizesAngleBracketPlaceholders
        )
        for token in tokens {
            guard let range = Range<AttributedString.Index>(token.range, in: text) else { continue }
            text[range].mergeAttributes(attributes(for: token.kind, format: format, style: style))
        }
    }

    /// The font used for all text in the given format.
    static func baseFont(for format: PromptFormat, style: HighlightStyle = .standard) -> Font {
        if format.isCode { return CodeHighlighter.font }
        return format == .markdown && style.usesMonospacedFont ? .body.monospaced() : .body
    }

    private static func baseAttributes(for format: PromptFormat, style: HighlightStyle) -> AttributeContainer {
        var container = AttributeContainer()
        container.font = baseFont(for: format, style: style)
        return container
    }

    // One case per token kind; splitting this switch would only scatter the color scheme.
    // swiftlint:disable:next cyclomatic_complexity
    private static func attributes(
        for kind: MarkdownToken.Kind,
        format: PromptFormat,
        style: HighlightStyle
    ) -> AttributeContainer {
        let font = baseFont(for: format, style: style)
        let palette = style.palette
        var container = AttributeContainer()
        switch kind {
        case .heading:
            container.font = font.bold()
            container.foregroundColor = palette.heading
        case .bold:
            container.font = font.bold()
        case .italic:
            container.font = font.italic()
        case .inlineCode:
            container.foregroundColor = palette.inlineCode
            container.backgroundColor = palette.inlineCode.opacity(0.1)
        case .codeBlock:
            container.foregroundColor = palette.codeBlock
        case .codeFence:
            container.foregroundColor = .secondary
        case .listMarker:
            container.font = font.bold()
            container.foregroundColor = palette.listMarker
        case .blockquote:
            container.font = font.italic()
            container.foregroundColor = palette.blockquote
        case .link:
            container.foregroundColor = palette.link
            container.underlineStyle = .single
        case .horizontalRule:
            container.foregroundColor = .secondary
        case .placeholder:
            container.font = font.bold()
            container.foregroundColor = palette.placeholder
            container.backgroundColor = palette.placeholder.opacity(0.15)
        }
        return container
    }
}
