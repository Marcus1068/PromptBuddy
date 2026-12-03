//
//  MarkdownHighlighter.swift
//  PromptBuddy
//

import SwiftUI

/// Turns `MarkdownTokenizer` tokens into attributes for the editor.
enum MarkdownHighlighter {
    /// A new highlighted attributed string for `string`.
    static func highlighted(_ string: String, format: PromptFormat) -> AttributedString {
        var text = AttributedString(string)
        apply(to: &text, format: format)
        return text
    }

    /// Resets all attributes in `text` and applies the highlighting. Only attributes change, never characters.
    static func apply(to text: inout AttributedString, format: PromptFormat) {
        let string = String(text.characters)
        text[text.startIndex..<text.endIndex].setAttributes(baseAttributes(for: format))

        for token in MarkdownTokenizer.tokens(in: string, format: format) {
            guard let range = Range<AttributedString.Index>(token.range, in: text) else { continue }
            text[range].mergeAttributes(attributes(for: token.kind, format: format))
        }
    }

    /// The font used for all text in the given format.
    static func baseFont(for format: PromptFormat) -> Font {
        format == .markdown ? .body.monospaced() : .body
    }

    private static func baseAttributes(for format: PromptFormat) -> AttributeContainer {
        var container = AttributeContainer()
        container.font = baseFont(for: format)
        return container
    }

    // One case per token kind; splitting this switch would only scatter the color scheme.
    // swiftlint:disable:next cyclomatic_complexity
    private static func attributes(for kind: MarkdownToken.Kind, format: PromptFormat) -> AttributeContainer {
        let font = baseFont(for: format)
        var container = AttributeContainer()
        switch kind {
        case .heading:
            container.font = font.bold()
            container.foregroundColor = .blue
        case .bold:
            container.font = font.bold()
        case .italic:
            container.font = font.italic()
        case .inlineCode:
            container.foregroundColor = .pink
            container.backgroundColor = .secondary.opacity(0.12)
        case .codeBlock:
            container.foregroundColor = .teal
        case .codeFence:
            container.foregroundColor = .secondary
        case .listMarker:
            container.font = font.bold()
            container.foregroundColor = .orange
        case .blockquote:
            container.font = font.italic()
            container.foregroundColor = .green
        case .link:
            container.foregroundColor = .indigo
            container.underlineStyle = .single
        case .horizontalRule:
            container.foregroundColor = .secondary
        case .placeholder:
            container.font = font.bold()
            container.foregroundColor = .purple
            container.backgroundColor = .purple.opacity(0.15)
        }
        return container
    }
}
