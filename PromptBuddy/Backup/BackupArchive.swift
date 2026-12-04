//
//  BackupArchive.swift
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

/// Converts a `LibraryBackup` to and from the ZIP file the user saves.
///
/// The archive contains `backup.json` with everything needed for a restore, plus a readable
/// copy of every prompt in `Prompts/`, so the backup is useful even without the app.
nonisolated enum BackupArchive {
    static let manifestPath = "backup.json"
    static let promptsFolder = "Prompts"

    /// The ZIP data for a backup.
    static func data(for backup: LibraryBackup) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        var entries = [ZipEntry(path: manifestPath, contents: try encoder.encode(backup))]

        let files = backup.prompts.map { prompt in
            PromptFile(
                title: prompt.title.isEmpty ? String(localized: "Neuer Prompt") : prompt.title,
                content: prompt.content,
                format: prompt.format,
                tags: prompt.tags,
                isFavorite: prompt.isFavorite
            )
        }
        let names = PromptFileCodec.uniqueFileNames(files.map(PromptFileCodec.fileName(for:)))
        for (name, file) in zip(names, files) {
            let contents = Data(PromptFileCodec.encode(file).utf8)
            entries.append(ZipEntry(path: "\(promptsFolder)/\(name)", contents: contents))
        }
        return try ZipArchive.archive(entries, date: backup.createdAt)
    }

    /// Reads a backup from ZIP data. Also accepts archives that Finder repacked into a folder.
    static func backup(from data: Data) throws -> LibraryBackup {
        let entries: [ZipEntry]
        do {
            entries = try ZipArchive.entries(in: data)
        } catch ZipArchiveError.notAZipArchive {
            throw BackupError.notABackup
        } catch {
            throw BackupError.damaged
        }

        let manifest = entries
            .filter { $0.path == manifestPath || $0.path.hasSuffix("/\(manifestPath)") }
            .min { $0.path.count < $1.path.count }
        guard let manifest else { throw BackupError.notABackup }

        let header = try? JSONSerialization.jsonObject(with: manifest.contents) as? [String: Any]
        guard let version = header?["formatVersion"] as? Int else { throw BackupError.notABackup }
        guard version <= LibraryBackup.currentFormatVersion else { throw BackupError.newerFormat }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            return try decoder.decode(LibraryBackup.self, from: manifest.contents)
        } catch {
            throw BackupError.damaged
        }
    }

    /// The suggested file name, for example "PromptBuddy Backup 2026-12-04".
    static func defaultFileName(for date: Date) -> String {
        let day = date.formatted(.iso8601.year().month().day())
        return String(localized: "PromptBuddy Backup \(day)")
    }
}
