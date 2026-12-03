//
//  PromptImporter.swift
//  PromptBuddy
//

import Foundation
import UniformTypeIdentifiers

/// Reads prompt files and folders chosen by the user or dropped on the window.
nonisolated enum PromptImporter {
    /// Content types offered in the open panel.
    static let importableTypes: [UTType] = [.plainText, .folder]
        + [UTType("net.daringfireball.markdown")].compactMap(\.self)

    /// File extensions that are imported when a folder is chosen.
    static let supportedExtensions: Set<String> = ["md", "markdown", "mdown", "mkd", "txt", "text", "prompt"]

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
            if supportedExtensions.contains(url.pathExtension.lowercased()) {
                urls.append(url)
            }
        }
        return urls.sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
    }
}
