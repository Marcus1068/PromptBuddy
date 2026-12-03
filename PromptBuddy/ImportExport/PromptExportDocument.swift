//
//  PromptExportDocument.swift
//  PromptBuddy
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
