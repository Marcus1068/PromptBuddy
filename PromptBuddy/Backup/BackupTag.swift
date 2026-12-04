//
//  BackupTag.swift
//  PromptBuddy
//

import Foundation

/// A tag in a backup.
nonisolated struct BackupTag: Codable, Equatable, Sendable {
    var name: String
    var color: String
    var createdAt: Date
}
