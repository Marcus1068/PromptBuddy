//
//  BackupError.swift
//  PromptBuddy
//

import Foundation

/// Reasons a backup can't be restored.
nonisolated enum BackupError: LocalizedError, Equatable {
    case notABackup
    case damaged
    case newerFormat

    var errorDescription: String? {
        switch self {
        case .notABackup:
            String(localized: "Die Datei ist kein PromptBuddy-Backup.")
        case .damaged:
            String(localized: "Das Backup ist beschädigt und kann nicht gelesen werden.")
        case .newerFormat:
            String(localized: "Das Backup stammt von einer neueren PromptBuddy-Version. Bitte aktualisiere die App.")
        }
    }
}
