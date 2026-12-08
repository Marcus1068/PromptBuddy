//
//  PromptImporter.swift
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
import UniformTypeIdentifiers

/// Reads prompt files and folders chosen by the user or dropped on the window.
nonisolated enum PromptImporter {
    /// Content types offered in the open panel. ZIP files are exported sequences or backups, which the library
    /// restores instead of reading them here.
    static let importableTypes: [UTType] = [.plainText, .sourceCode, .json, .html, .folder, .zip]
        + [UTType("net.daringfireball.markdown")].compactMap(\.self)
        + PromptFormat.codeFormats.flatMap(\.importedFileExtensions).compactMap { UTType(filenameExtension: $0) }

    /// File extensions that are imported when a folder is chosen: prose and every supported language.
    static let supportedExtensions = Set(PromptFormat.allCases.flatMap(\.importedFileExtensions))

    /// Folders of build products and dependencies, skipped when a folder is imported, so importing a project
    /// brings in its own code and not thousands of library files.
    static let skippedFolderNames: Set<String> = [
        "node_modules", "build", "dist", "DerivedData", "Pods", "Carthage", "vendor", "venv", "__pycache__"
    ]

    struct Result: Sendable {
        var files: [PromptFile] = []
        var failedFileNames: [String] = []
    }

    /// Loads every supported file at `urls`. Folders are searched recursively.
    static func loadFiles(at urls: [URL]) -> Result {
        var result = Result()
        for url in urls {
            let isScoped = url.startAccessingSecurityScopedResource()
            defer {
                if isScoped { url.stopAccessingSecurityScopedResource() }
            }

            if isDirectory(url) {
                for fileURL in supportedFiles(in: url) {
                    load(fileURL, into: &result)
                }
            } else {
                load(url, into: &result)
            }
        }
        return result
    }

    private static func load(_ url: URL, into result: inout Result) {
        do {
            let text = try String(contentsOf: url, encoding: .utf8)
            result.files.append(PromptFileCodec.decode(text, fileName: url.lastPathComponent))
        } catch {
            result.failedFileNames.append(url.lastPathComponent)
        }
    }

    private static func isDirectory(_ url: URL) -> Bool {
        (try? url.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true
    }

    private static func supportedFiles(in directory: URL) -> [URL] {
        guard let enumerator = FileManager.default.enumerator(
            at: directory,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles, .skipsPackageDescendants]
        ) else { return [] }

        var urls: [URL] = []
        while let url = enumerator.nextObject() as? URL {
            if skippedFolderNames.contains(url.lastPathComponent), isDirectory(url) {
                enumerator.skipDescendants()
            } else if supportedExtensions.contains(url.pathExtension.lowercased()) {
                urls.append(url)
            }
        }
        return urls.sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
    }
}
