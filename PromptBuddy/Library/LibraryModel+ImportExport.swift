//
//  LibraryModel+ImportExport.swift
//  PromptBuddy
//

import Foundation
import SwiftData
import UniformTypeIdentifiers

/// Importing prompt files and preparing exports.
extension LibraryModel {
    func importFiles(at urls: [URL]) {
        let result = PromptImporter.loadFiles(at: urls)
        for file in result.files {
            let prompt = Prompt(title: file.title, content: file.content, format: file.format)
            prompt.isFavorite = file.isFavorite
            modelContext.insert(prompt)
            for name in file.tags {
                if let tag = tagStore.tag(named: name) {
                    tagStore.add(tag, to: prompt)
                }
            }
        }
        save()

        var message = String(localized: "\(result.files.count) Prompts importiert.")
        if !result.failedFileNames.isEmpty {
            let names = result.failedFileNames.formatted(.list(type: .and))
            message += "\n" + String(localized: "Nicht lesbar: \(names)")
        }
        alertMessage = message
    }

    /// Prepares the export panel. One prompt becomes a file, several become a folder.
    func export(_ prompts: [Prompt]) {
        guard !prompts.isEmpty else {
            alertMessage = String(localized: "Es gibt keine Prompts zum Exportieren.")
            return
        }

        let files = prompts.map(Self.promptFile(for:))
        let names = PromptFileCodec.uniqueFileNames(files.map(PromptFileCodec.fileName(for:)))
        let exported = zip(names, files).map { ExportedFile(name: $0, contents: PromptFileCodec.encode($1)) }
        let document = PromptExportDocument(files: exported)

        if let file = files.first, let name = names.first, files.count == 1 {
            exportRequest = ExportRequest(
                document: document,
                contentType: UTType(filenameExtension: file.format.fileExtension) ?? .plainText,
                defaultFilename: URL(filePath: name).deletingPathExtension().lastPathComponent
            )
        } else {
            exportRequest = ExportRequest(
                document: document,
                contentType: .folder,
                defaultFilename: String(localized: "PromptBuddy Export")
            )
        }
    }

    func exportAllPrompts() {
        let prompts = (try? modelContext.fetch(FetchDescriptor<Prompt>(sortBy: [SortDescriptor(\.title)]))) ?? []
        export(prompts)
    }

    static func promptFile(for prompt: Prompt) -> PromptFile {
        PromptFile(
            title: prompt.displayTitle,
            content: prompt.content,
            format: prompt.format,
            tags: prompt.sortedTags.map(\.name),
            isFavorite: prompt.isFavorite
        )
    }
}
