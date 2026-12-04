//
//  WidgetPromptItem.swift
//  PromptBuddy
//

import Foundation

/// A prompt as the widgets see it: everything needed to show and copy it without opening the library.
nonisolated struct WidgetPromptItem: Codable, Hashable, Identifiable, Sendable {
    /// The prompt's SwiftData identifier, encoded as a string.
    let id: String
    let title: String
    let content: String
    let hasPlaceholders: Bool
    let isFavorite: Bool
    let lastUsedAt: Date?
}
