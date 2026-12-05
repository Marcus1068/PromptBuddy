//
//  SnippetExpander.swift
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

/// Inserts snippets: `{{>Titel}}` is replaced with the text of the prompt with that title, so recurring parts such
/// as a role description only have to be kept in one place. Snippets may contain snippets themselves; a prompt that
/// includes itself, directly or in a loop, is left as written. Unknown titles stay in the text too.
nonisolated enum SnippetExpander {
    /// How deep snippets may be nested.
    static let maximumDepth = 8

    /// Matches `{{>Titel}}`. Capture 1 is the title.
    static var pattern: Regex<(Substring, Substring)> {
        #/\{\{\s*>\s*([^{}\n]+?)\s*\}\}/#
    }

    /// The key titles are compared by: without surrounding whitespace, ignoring case and diacritics.
    static func key(for title: some StringProtocol) -> String {
        title.trimmingCharacters(in: .whitespaces)
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }

    /// Whether the text contains at least one snippet reference.
    static func containsSnippets(_ text: String) -> Bool {
        text.contains(pattern)
    }

    /// The ranges of all snippet references, for highlighting.
    static func ranges(in text: String) -> [Range<String.Index>] {
        text.matches(of: pattern).map(\.range)
    }

    /// The text with every snippet replaced.
    /// - Parameters:
    ///   - ownTitle: The title of the prompt the text belongs to, so it can't include itself.
    ///   - lookup: The content of the prompt with the given title key, see ``key(for:)``.
    static func expand(_ text: String, ownTitle: String? = nil, lookup: (String) -> String?) -> String {
        expand(text, visited: Set(ownTitle.map { [key(for: $0)] } ?? []), depth: 0, lookup: lookup)
    }

    private static func expand(
        _ text: String,
        visited: Set<String>,
        depth: Int,
        lookup: (String) -> String?
    ) -> String {
        guard depth < maximumDepth else { return text }
        var result = ""
        var position = text.startIndex
        for match in text.matches(of: pattern) {
            let title = key(for: match.output.1)
            guard !visited.contains(title), let content = lookup(title) else { continue }
            result += text[position..<match.range.lowerBound]
            result += expand(content, visited: visited.union([title]), depth: depth + 1, lookup: lookup)
            position = match.range.upperBound
        }
        result += text[position...]
        return result
    }
}
