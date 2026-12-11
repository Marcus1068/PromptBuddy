//
//  LibraryModel+ImportExport.swift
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
import UniformTypeIdentifiers

/// Importing prompt files and preparing exports.
extension LibraryModel {
    /// Imports prompt files and folders. ZIP files, such as exported sequences and backups, are restored like a
    /// backup, so their sequences and tags come along.
    func importFiles(at urls: [URL]) {
        let archives = urls.filter { $0.pathExtension.lowercased() == "zip" }
        let files = urls.filter { $0.pathExtension.lowercased() != "zip" }
        var messages: [String] = []
        if !files.isEmpty {
            messages.append(importPromptFiles(at: files))
        }
        for archive in archives {
            messages.append(restoreMessage(from: archive))
        }
        alertMessage = messages.joined(separator: "\n\n")
    }

    /// Imports Markdown and text files and returns what to tell the user.
    private func importPromptFiles(at urls: [URL]) -> String {
        let result = PromptImporter.loadFiles(at: urls)
        var promptsWithoutMetadata: [Prompt] = []
        for file in result.files {
            let prompt = Prompt(title: file.title, content: file.content, format: file.format)
            if !file.hasFrontMatter {
                promptsWithoutMetadata.append(prompt)
            }
            prompt.isFavorite = file.isFavorite
            modelContext.insert(prompt)
            for name in file.tags {
                if let tag = tagStore.tag(named: name) {
                    tagStore.add(tag, to: prompt)
                }
            }
        }
        save()
        suggestMetadataForImported(promptsWithoutMetadata)

        var message = String(localized: "\(result.files.count) Prompts importiert.")
        if !result.failedFileNames.isEmpty {
            let names = result.failedFileNames.formatted(.list(type: .and))
            message += "\n" + String(localized: "Nicht lesbar: \(names)")
        }
        return message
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
        let descriptor = FetchDescriptor<Prompt>(predicate: Prompt.inLibrary, sortBy: [SortDescriptor(\.title)])
        let prompts = (try? modelContext.fetch(descriptor)) ?? []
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
