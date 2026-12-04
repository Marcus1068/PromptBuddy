//
//  BackupRestoreSummary.swift
//  PromptBuddy
//
//  Copyright (C) 2026 Marcus Deuß
//  SPDX-License-Identifier: GPL-3.0-or-later
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.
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
