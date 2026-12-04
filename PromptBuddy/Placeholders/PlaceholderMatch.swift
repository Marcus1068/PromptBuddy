//
//  PlaceholderMatch.swift
//  PromptBuddy
//

import Foundation

/// One occurrence of a placeholder in a text.
nonisolated struct PlaceholderMatch: Equatable, Sendable {
    /// The range of the whole placeholder, including `{{ }}` or `< >`.
    let range: Range<String.Index>
    /// The name without brackets and surrounding whitespace.
    let name: String
    let syntax: PlaceholderSyntax
}
