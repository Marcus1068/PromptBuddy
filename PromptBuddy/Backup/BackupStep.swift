//
//  BackupStep.swift
//  PromptBuddy
//

import Foundation

/// One step of a sequence in a backup, pointing to a `BackupPrompt` by its `id`.
nonisolated struct BackupStep: Codable, Equatable, Sendable {
    var promptID: UUID
    var note: String
}
