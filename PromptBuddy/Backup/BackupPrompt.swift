//
//  BackupPrompt.swift
//  PromptBuddy
//

import Foundation

/// A prompt in a backup. `id` only exists inside the backup, so sequence steps can refer to it.
nonisolated struct BackupPrompt: Codable, Equatable, Sendable {
    var id: UUID
    var title: String
    var content: String
    var format: PromptFormat
    var isFavorite: Bool
    var useCount: Int
    var createdAt: Date
    var updatedAt: Date
    var lastUsedAt: Date?
    /// Tag names.
    var tags: [String]

    /// Identifies the same prompt across libraries: equal title and text, ignoring surrounding whitespace.
    var duplicateKey: String {
        Self.duplicateKey(title: title, content: content)
    }

    static func duplicateKey(title: String, content: String) -> String {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let content = content.replacing("\r\n", with: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        return title + "\u{1F}" + content
    }
}
