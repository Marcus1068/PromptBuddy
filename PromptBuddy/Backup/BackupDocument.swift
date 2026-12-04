//
//  BackupDocument.swift
//  PromptBuddy
//

import SwiftUI
import UniformTypeIdentifiers

/// The ZIP file handed to `fileExporter` when saving a backup.
nonisolated struct BackupDocument: FileDocument {
    static let readableContentTypes: [UTType] = [.zip]

    let data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        self.data = data
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
