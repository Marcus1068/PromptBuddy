//
//  LibraryBackup.swift
//  PromptBuddy
//

import Foundation

/// The complete library as stored in `backup.json` inside a backup archive.
///
/// The format is independent of SwiftData so that backups stay readable when the models change.
nonisolated struct LibraryBackup: Codable, Equatable, Sendable {
    /// Increased when the format changes in a way older app versions can't read.
    static let currentFormatVersion = 1

    var formatVersion = Self.currentFormatVersion
    var createdAt: Date
    var appVersion: String
    var tags: [BackupTag] = []
    var prompts: [BackupPrompt] = []
    var sequences: [BackupSequence] = []
}
