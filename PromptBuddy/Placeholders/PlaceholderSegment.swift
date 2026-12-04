//
//  PlaceholderSegment.swift
//  PromptBuddy
//

import Foundation

/// A piece of prompt text: either plain text or a placeholder. Used to draw the fill-in preview.
nonisolated enum PlaceholderSegment: Equatable, Sendable {
    case text(String)
    /// `original` is the placeholder as written, for example `<path>`.
    case placeholder(name: String, original: String)
}
