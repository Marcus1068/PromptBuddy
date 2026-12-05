//
//  LibraryModel+Backup.swift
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
import SwiftData

/// Saving the whole library or a single sequence to a ZIP file, and restoring it.
extension LibraryModel {
    /// Packs all prompts, tags and sequences and opens the save panel.
    func createBackup() {
        let backup = BackupMaker.makeBackup(from: modelContext, appVersion: AppInfo.current.version)
        do {
            let data = try BackupArchive.data(for: backup)
            let promptCount = backup.prompts.count
            backupRequest = BackupRequest(
                document: BackupDocument(data: data),
                defaultFilename: BackupArchive.defaultFileName(for: backup.createdAt),
                savedMessage: String(localized: "Backup mit \(promptCount) Prompts gespeichert.")
            )
        } catch {
            alertMessage = String(localized: "Das Backup konnte nicht erstellt werden: \(error.localizedDescription)")
        }
    }

    /// Packs one sequence with its prompts and tags and opens the save panel. The file can be imported into any
    /// library, for example by a colleague, like a backup.
    func export(_ sequence: PromptSequence) {
        let backup = BackupMaker.makeBackup(of: sequence, appVersion: AppInfo.current.version)
        let name = sequence.displayName
        do {
            let data = try BackupArchive.data(for: backup)
            backupRequest = BackupRequest(
                document: BackupDocument(data: data),
                defaultFilename: SequenceShareFile.fileName(for: name),
                savedMessage: String(localized: "Ablauf „\(name)“ exportiert.")
            )
        } catch {
            alertMessage = String(localized: "Der Ablauf konnte nicht exportiert werden: \(error.localizedDescription)")
        }
    }

    /// Called when the save panel closed.
    func finishBackup(_ result: Result<URL, any Error>) {
        let savedMessage = backupRequest?.savedMessage
        backupRequest = nil
        switch result {
        case .success:
            alertMessage = savedMessage
        case .failure(let error):
            alertMessage = error.localizedDescription
        }
    }

    /// Adds everything from a backup file that isn't in the library yet and reports what was imported.
    func restoreBackup(from url: URL) {
        alertMessage = restoreMessage(from: url)
    }

    /// Restores a backup or an exported sequence and returns what to tell the user.
    func restoreMessage(from url: URL) -> String {
        let isScoped = url.startAccessingSecurityScopedResource()
        defer {
            if isScoped { url.stopAccessingSecurityScopedResource() }
        }

        do {
            let backup = try BackupArchive.backup(from: Data(contentsOf: url))
            let summary = BackupRestorer(modelContext: modelContext).restore(backup)
            save()
            mergeDuplicateTags()
            return summary.message
        } catch let error as BackupError {
            return error.localizedDescription
        } catch {
            return String(localized: "Das Backup konnte nicht gelesen werden: \(error.localizedDescription)")
        }
    }
}
