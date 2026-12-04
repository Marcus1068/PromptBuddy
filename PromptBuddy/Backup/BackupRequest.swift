//
//  BackupRequest.swift
//  PromptBuddy
//

import Foundation

/// Everything the UI needs to present the save panel for a backup.
struct BackupRequest {
    let document: BackupDocument
    let defaultFilename: String
}
