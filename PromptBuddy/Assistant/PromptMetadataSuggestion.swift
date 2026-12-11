//
//  PromptMetadataSuggestion.swift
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

/// A suggested title and tags for a prompt.
nonisolated struct PromptMetadataSuggestion: Equatable, Sendable {
    /// The most tags a suggestion offers.
    static let maximumTagCount = 3

    var title: String
    var tags: [String]

    /// Cleans up what the model wrote: the title without quotes and at most `PromptTitleSuggester.maximumLength`
    /// long; the tags without `#`, without duplicates, at most `maximumTagCount`, and spelled like an existing tag
    /// where one matches, so "swift" becomes the existing "Swift".
    init(rawTitle: String, rawTags: [String], existingTags: [String]) {
        var title = rawTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        title = title.trimmingCharacters(in: CharacterSet(charactersIn: "\"'„“”«»"))
        if title.count > PromptTitleSuggester.maximumLength {
            title = String(title.prefix(PromptTitleSuggester.maximumLength - 1)) + "…"
        }
        self.title = title

        let existing = Dictionary(
            existingTags.map { (TagNameNormalizer.key(for: $0), $0) },
            uniquingKeysWith: { first, _ in first }
        )
        var seen = Set<String>()
        var tags: [String] = []
        for rawTag in rawTags {
            let name = TagNameNormalizer.normalize(rawTag)
            let key = TagNameNormalizer.key(for: name)
            guard !name.isEmpty, seen.insert(key).inserted else { continue }
            tags.append(existing[key] ?? name)
            if tags.count == Self.maximumTagCount { break }
        }
        self.tags = tags
    }
}
