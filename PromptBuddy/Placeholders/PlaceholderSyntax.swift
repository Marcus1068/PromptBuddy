//
//  PlaceholderSyntax.swift
//  PromptBuddy
//

import Foundation

/// How a placeholder is written in the prompt text.
nonisolated enum PlaceholderSyntax: Sendable {
    /// `{{Name}}`
    case braces
    /// `<Name>`
    case angleBrackets
}
