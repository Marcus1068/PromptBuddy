//
//  PromptReferenceCheck.swift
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

/// Finds placeholders and snippets that a rewritten prompt lost, so the person is warned before taking it over.
nonisolated enum PromptReferenceCheck {
    /// The placeholders (`{{Name}}`, `<Name>`) and snippets (`{{>Title}}`) of `original` that `rewritten` no longer
    /// has, written as they appear in `original`, in order.
    static func missingReferences(in rewritten: String, comparedTo original: String) -> [String] {
        let kept = Set(PlaceholderParser.placeholders(in: rewritten))
        let keptSnippets = Set(snippetKeys(in: rewritten))

        var seen = Set<String>()
        var missing: [String] = []
        for match in PlaceholderParser.matches(in: original) where !kept.contains(match.name) {
            if seen.insert("p:" + match.name).inserted {
                missing.append(String(original[match.range]))
            }
        }
        for range in SnippetExpander.ranges(in: original) {
            let reference = String(original[range])
            let key = snippetKey(reference)
            if !keptSnippets.contains(key), seen.insert("s:" + key).inserted {
                missing.append(reference)
            }
        }
        return missing
    }

    private static func snippetKeys(in text: String) -> [String] {
        SnippetExpander.ranges(in: text).map { snippetKey(String(text[$0])) }
    }

    /// `{{>Rolle Experte}}` → the lookup key of "Rolle Experte".
    private static func snippetKey(_ reference: String) -> String {
        let inner = reference.dropFirst(2).dropLast(2).drop { $0 == ">" || $0.isWhitespace }
        return SnippetExpander.key(for: inner)
    }
}
