//
//  SearchMatch.swift
//  PromptBuddy
//

import Foundation

/// Finds the places where a search query occurs in a text, with the same rules as the search itself:
/// case and accents don't matter, so "uber" finds "Über".
nonisolated enum SearchMatch {
    /// Every occurrence of `query` in `text`, in order and without overlaps. Empty for an empty query.
    static func ranges(of query: String, in text: String) -> [Range<String.Index>] {
        let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return [] }

        var ranges: [Range<String.Index>] = []
        var searchRange = text.startIndex..<text.endIndex
        while let range = text.range(
            of: query,
            options: [.caseInsensitive, .diacriticInsensitive],
            range: searchRange,
            locale: .current
        ) {
            ranges.append(range)
            searchRange = range.upperBound..<text.endIndex
        }
        return ranges
    }

    /// `text` starting shortly before the first occurrence of `query`, so a match far into the text is visible
    /// in a short preview. The cut starts at a word and is marked with "…". Without a match `text` stays as it is.
    static func excerpt(of text: String, around query: String, context: Int = 30) -> String {
        guard let match = ranges(of: query, in: text).first else { return text }
        let offset = text.distance(from: text.startIndex, to: match.lowerBound)
        guard offset > context else { return text }

        var start = text.index(match.lowerBound, offsetBy: -context)
        // Inside a word, begin after the next space so no word is cut in half.
        let startsInsideWord = text[text.index(before: start)] != " "
        if startsInsideWord, let space = text[start..<match.lowerBound].firstIndex(of: " ") {
            start = text.index(after: space)
        }
        return "…" + text[start...]
    }
}
