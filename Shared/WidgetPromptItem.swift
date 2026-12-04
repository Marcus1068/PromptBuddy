//
//  WidgetPromptItem.swift
//  PromptBuddy
//

import Foundation

/// A prompt as the widgets see it: everything needed to show and copy it without opening the library.
nonisolated struct WidgetPromptItem: Codable, Hashable, Identifiable, Sendable {
    /// The prompt's `uuid`, the identifier that is the same on every device.
    let id: String
    let title: String
    let content: String
    let hasPlaceholders: Bool
    let isFavorite: Bool
    let lastUsedAt: Date?
    var tags: [String] = []
}
