//
//  PromptExportDocument.swift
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

import SwiftUI
import UniformTypeIdentifiers

/// One file to write during an export.
nonisolated struct ExportedFile: Sendable {
    let name: String
    let contents: String
}

/// The document handed to `fileExporter`: one file for a single prompt, a folder for several.
nonisolated struct PromptExportDocument: FileDocument {
    static let readableContentTypes: [UTType] = [.plainText]

    let files: [ExportedFile]

    init(files: [ExportedFile]) {
        self.files = files
    }

    init(configuration: ReadConfiguration) throws {
        throw CocoaError(.featureUnsupported)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        if files.count == 1, let file = files.first {
            return FileWrapper(regularFileWithContents: Data(file.contents.utf8))
        }

        var wrappers: [String: FileWrapper] = [:]
        for file in files {
            let wrapper = FileWrapper(regularFileWithContents: Data(file.contents.utf8))
            wrapper.preferredFilename = file.name
            wrappers[file.name] = wrapper
        }
        return FileWrapper(directoryWithFileWrappers: wrappers)
    }
}

/// Everything the UI needs to present the export panel.
struct ExportRequest {
    let document: PromptExportDocument
    let contentType: UTType
    let defaultFilename: String
}
