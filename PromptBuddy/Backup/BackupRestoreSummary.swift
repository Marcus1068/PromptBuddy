//
//  BackupRestoreSummary.swift
//  PromptBuddy
//

import Foundation

/// What a restore added and what it skipped because it was already there.
struct BackupRestoreSummary: Equatable {
    var importedPrompts = 0
    var skippedPrompts = 0
    var importedSequences = 0
    var skippedSequences = 0
    var importedTags = 0

    var skippedEntries: Int {
        skippedPrompts + skippedSequences
    }

    var importedAnything: Bool {
        importedPrompts + importedSequences + importedTags > 0
    }

    /// The text shown to the user after the restore.
    var message: String {
        var lines: [String] = []
        if importedAnything {
            lines.append(String(localized: "\(importedPrompts) Prompts importiert."))
            lines.append(String(localized: "\(importedSequences) Abläufe importiert."))
            lines.append(String(localized: "\(importedTags) Tags neu angelegt."))
        } else {
            lines.append(String(localized: "Alle Einträge aus dem Backup sind schon vorhanden."))
        }
        if skippedEntries > 0 {
            lines.append(String(localized: "\(skippedEntries) doppelte Einträge übersprungen."))
        }
        return lines.joined(separator: "\n")
    }
}
