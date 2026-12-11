//
//  PromptFileCodec.swift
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

/// Reads and writes prompt files with an optional YAML-style front matter:
///
/// ```
/// ---
/// title: Code Review
/// format: markdown
/// favorite: true
/// tags: [Swift, Review]
/// ---
/// The prompt text…
/// ```
///
/// Files without front matter are imported as they are: the file name becomes the title.
///
/// Source code is written and read without front matter, so an exported `.swift` or `.yaml` file stays valid code.
/// Its title comes from the file name and its language from the extension.
nonisolated enum PromptFileCodec {
    private static let delimiter = "---"
    private static let knownKeys: Set<String> = ["title", "format", "favorite", "tags"]

    /// The file contents for a prompt, including front matter.
    static func encode(_ file: PromptFile) -> String {
        guard !file.format.isCode else { return file.content }
        var header = [delimiter]
        header.append("title: \(singleLine(file.title))")
        header.append("format: \(file.format.rawValue)")
        if file.isFavorite {
            header.append("favorite: true")
        }
        if !file.tags.isEmpty {
            header.append("tags: [\(file.tags.map(singleLine).joined(separator: ", "))]")
        }
        header.append(delimiter)
        return header.joined(separator: "\n") + "\n" + file.content
    }

    /// Parses file contents. `fileName` supplies the title and format when there's no front matter.
    static func decode(_ text: String, fileName: String) -> PromptFile {
        let url = URL(filePath: fileName)
        let normalized = text.replacing("\r\n", with: "\n")
        var file = PromptFile(
            title: url.deletingPathExtension().lastPathComponent,
            content: normalized,
            format: PromptFormat(fileExtension: url.pathExtension)
        )

        guard !file.format.isCode else { return file }

        let lines = normalized.split(separator: "\n", omittingEmptySubsequences: false)
        guard lines.first == Substring(delimiter),
              let closingIndex = lines.dropFirst().firstIndex(of: Substring(delimiter)) else {
            return withDetectedLanguage(file)
        }

        let header = lines[1..<closingIndex]
        let entries = header.compactMap(parseEntry)
        guard !entries.isEmpty else { return withDetectedLanguage(file) }

        for (key, value) in entries {
            switch key {
            case "title" where !value.isEmpty:
                file.title = value
            case "format":
                file.format = PromptFormat(rawValue: value) ?? file.format
            case "favorite":
                file.isFavorite = ["true", "yes", "ja"].contains(value.lowercased())
            case "tags":
                file.tags = parseList(value)
            default:
                break
            }
        }
        file.content = lines[(closingIndex + 1)...].joined(separator: "\n")
        file.hasFrontMatter = true
        return file
    }

    /// A text file without front matter that reads like source code gets that language, for example a `.txt`
    /// with a Python script. Markdown files stay Markdown.
    private static func withDetectedLanguage(_ file: PromptFile) -> PromptFile {
        guard file.format == .plainText, let language = CodeLanguageDetector.detect(file.content) else { return file }
        var detected = file
        detected.format = language
        return detected
    }

    /// A safe file name for a prompt, including the extension for its format.
    static func fileName(for file: PromptFile) -> String {
        "\(safeBaseName(file.title, fallback: "Prompt")).\(file.format.fileExtension)"
    }

    /// `name` without characters that file systems reject, leading dots or line breaks, at most 100 characters
    /// long. Without an extension. `fallback` is used when nothing is left.
    static func safeBaseName(_ name: String, fallback: String) -> String {
        let forbidden: Set<Character> = ["/", "\\", ":", "*", "?", "\"", "<", ">", "|"]
        var base = String(name.map { forbidden.contains($0) || $0.isNewline ? "-" : $0 })
            .trimmingCharacters(in: .whitespaces)
        while base.hasPrefix(".") {
            base.removeFirst()
        }
        return base.isEmpty ? fallback : String(base.prefix(100))
    }

    /// Makes file names unique (ignoring case) by appending " 2", " 3", … before the extension.
    static func uniqueFileNames(_ names: [String]) -> [String] {
        var used = Set<String>()
        return names.map { name in
            let url = URL(filePath: name)
            let base = url.deletingPathExtension().lastPathComponent
            let suffix = url.pathExtension.isEmpty ? "" : ".\(url.pathExtension)"
            var candidate = name
            var counter = 2
            while used.contains(candidate.lowercased()) {
                candidate = "\(base) \(counter)\(suffix)"
                counter += 1
            }
            used.insert(candidate.lowercased())
            return candidate
        }
    }

    // MARK: - Parsing helpers

    private static func parseEntry(_ line: Substring) -> (key: String, value: String)? {
        guard let colon = line.firstIndex(of: ":") else { return nil }
        let key = line[..<colon].trimmingCharacters(in: .whitespaces).lowercased()
        guard knownKeys.contains(key) else { return nil }
        let value = line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
        return (key, unquote(value))
    }

    private static func parseList(_ value: String) -> [String] {
        var inner = Substring(value)
        if inner.hasPrefix("[") { inner = inner.dropFirst() }
        if inner.hasSuffix("]") { inner = inner.dropLast() }
        return TagNameNormalizer.split(inner.split(separator: ",").map { unquote(String($0)) }.joined(separator: ","))
    }

    private static func unquote(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespaces)
        guard trimmed.count >= 2,
              let first = trimmed.first, let last = trimmed.last,
              first == last, first == "\"" || first == "'" else { return trimmed }
        return String(trimmed.dropFirst().dropLast())
    }

    private static func singleLine(_ value: String) -> String {
        value.split(whereSeparator: \.isNewline).joined(separator: " ")
    }
}
