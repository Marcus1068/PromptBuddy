//
//  SequenceShareFile.swift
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

import CoreTransferable
import Foundation
import UniformTypeIdentifiers

/// A sequence packed as a ZIP file for the share menu, such as AirDrop to a colleague. It has the backup format, so
/// the receiver imports it with "Import" or by dropping it on the prompt list.
nonisolated struct SequenceShareFile: Transferable {
    let backup: LibraryBackup
    let sequenceName: String

    /// For example "Sequence – Blog Post", without the extension.
    static func fileName(for sequenceName: String) -> String {
        let name = String(localized: "Ablauf – \(sequenceName)")
        return PromptFileCodec.safeBaseName(name, fallback: String(localized: "Ablauf"))
    }

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .zip) { file in
            let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let url = folder.appending(path: fileName(for: file.sequenceName)).appendingPathExtension("zip")
            try BackupArchive.data(for: file.backup).write(to: url)
            return SentTransferredFile(url)
        }
    }
}

extension SequenceShareFile {
    /// The file for a stored sequence.
    @MainActor
    init(sequence: PromptSequence) {
        self.init(
            backup: BackupMaker.makeBackup(of: sequence, appVersion: AppInfo.current.version),
            sequenceName: sequence.displayName
        )
    }
}
