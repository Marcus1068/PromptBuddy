//
//  SearchHighlighter.swift
//  PromptBuddy
//

import SwiftUI

/// Marks the places where the search query occurs with a yellow background, like a highlighter pen.
enum SearchHighlighter {
    /// The background of a match. Transparent enough to keep the text readable in light and dark mode.
    static let markerColor = Color.yellow.opacity(0.45)

    /// `string` with every occurrence of `query` marked.
    static func highlighted(_ string: String, query: String) -> AttributedString {
        var text = AttributedString(string)
        apply(to: &text, query: query)
        return text
    }

    /// Marks every occurrence of `query` in `text`. Only attributes change, never characters.
    static func apply(to text: inout AttributedString, query: String) {
        let string = String(text.characters)
        for range in SearchMatch.ranges(of: query, in: string) {
            guard let attributedRange = Range<AttributedString.Index>(range, in: text) else { continue }
            text[attributedRange].backgroundColor = markerColor
        }
    }
}
