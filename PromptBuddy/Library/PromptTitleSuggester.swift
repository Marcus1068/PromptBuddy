//
//  PromptTitleSuggester.swift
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

/// Suggests a title and format for text that was pasted or imported without metadata.
/// For source code the title is the first type, function or file-like name, not the first line.
nonisolated enum PromptTitleSuggester {
    /// Maximum length of a suggested title.
    static let maximumLength = 60

    /// For source code the name of the first declared type, function or table, such as `Greeting` for
    /// `struct Greeting: View`. Otherwise, and when code declares nothing, the first line as `title(for:)` finds it.
    static func title(for content: String, format: PromptFormat) -> String? {
        if format.isCode, let match = content.firstMatch(of: declarationPattern) {
            return String(match.output.name)
        }
        return title(for: content)
    }

    private static var declarationPattern: Regex<(Substring, name: Substring)> {
        // swiftlint:disable:next line_length
        #/(?i:\b(?:struct|class|enum|protocol|actor|extension|func|def|function|interface|type|create table|create view))\s+(?<name>[A-Za-z_][\w.]*)/#
    }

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

    /// Guesses the format of pasted text: a code language if it reads like source code, otherwise Markdown or
    /// plain text.
    static func format(for content: String) -> PromptFormat {
        CodeLanguageDetector.format(for: content)
    }

    /// Guesses whether prose is Markdown, based on block-level syntax.
    static func proseFormat(for content: String) -> PromptFormat {
        let hasMarkdown = MarkdownTokenizer.tokens(in: content, format: .markdown).contains { token in
            switch token.kind {
            case .heading, .codeFence, .listMarker, .blockquote, .bold, .link: true
            default: false
            }
        }
        return hasMarkdown ? .markdown : .plainText
    }
}
