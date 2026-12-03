//
//  PromptTitleSuggester.swift
//  PromptBuddy
//

import Foundation

/// Suggests a title and format for text that was pasted or imported without metadata.
nonisolated enum PromptTitleSuggester {
    /// Maximum length of a suggested title.
    static let maximumLength = 60

    /// The first non-empty line, without Markdown heading or list markers, shortened to `maximumLength`.
    static func title(for content: String) -> String? {
        for line in content.split(whereSeparator: \.isNewline) {
            var candidate = Substring(line.trimmingCharacters(in: .whitespaces))
            while let first = candidate.first, "#>-*+ ".contains(first) {
                candidate = candidate.dropFirst()
            }
            let trimmed = candidate.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty, !trimmed.hasPrefix("```") else { continue }
            if trimmed.count > maximumLength {
                return String(trimmed.prefix(maximumLength - 1)) + "…"
            }
            return trimmed
        }
        return nil
    }

    /// Guesses whether pasted text is Markdown, based on block-level syntax.
    static func format(for content: String) -> PromptFormat {
        let hasMarkdown = MarkdownTokenizer.tokens(in: content, format: .markdown).contains { token in
            switch token.kind {
            case .heading, .codeFence, .listMarker, .blockquote, .bold, .link: true
            default: false
            }
        }
        return hasMarkdown ? .markdown : .plainText
    }
}
