//
//  BackupSequence.swift
//  PromptBuddy
//

import Foundation

/// A sequence in a backup. The order of `steps` is the order of the sequence.
nonisolated struct BackupSequence: Codable, Equatable, Sendable {
    var name: String
    var notes: String
    var createdAt: Date
    var updatedAt: Date
    var steps: [BackupStep]
}
