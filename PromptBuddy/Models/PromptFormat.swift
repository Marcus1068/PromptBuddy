//
//  PromptFormat.swift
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

/// The text format a prompt is written in. Controls syntax highlighting, placeholders and the export file extension.
///
/// Stored as its raw value, so new cases need no schema change. Never rename a raw value: it's synced and exported.
nonisolated enum PromptFormat: String, CaseIterable, Identifiable, Codable, Sendable {
    case markdown
    case plainText
    case swift
    case python
    case javascript
    case typescript
    case json
    case yaml
    case shell
    case html
    case css
    case sql

    var id: Self { self }

    /// The formats for prose, shown directly in the format picker.
    static let textFormats: [PromptFormat] = [.markdown, .plainText]

    /// The source code formats, shown in the "Code" menu of the format picker.
    static let codeFormats: [PromptFormat] = [
        .swift, .python, .javascript, .typescript, .json, .yaml, .shell, .html, .css, .sql
    ]

    /// Whether the entry is source code: shown in a monospaced font and copied exactly as written, without
    /// placeholders or snippets.
    var isCode: Bool {
        codeLanguage != nil
    }

    /// The highlighting rules for source code, or `nil` for Markdown and plain text.
    var codeLanguage: CodeLanguage? {
        switch self {
        case .markdown, .plainText: nil
        case .swift: .swift
        case .python: .python
        case .javascript: .javaScript
        case .typescript: .typeScript
        case .json: .json
        case .yaml: .yaml
        case .shell: .shell
        case .html: .html
        case .css: .css
        case .sql: .sql
        }
    }

    /// Short, user-facing name of the format.
    var displayName: String {
        switch self {
        case .markdown: "Markdown"
        case .plainText: "Text"
        case .swift: "Swift"
        case .python: "Python"
        case .javascript: "JavaScript"
        case .typescript: "TypeScript"
        case .json: "JSON"
        case .yaml: "YAML"
        case .shell: "Shell"
        case .html: "HTML"
        case .css: "CSS"
        case .sql: "SQL"
        }
    }

    /// File extension used when exporting a prompt in this format.
    var fileExtension: String {
        switch self {
        case .markdown: "md"
        case .plainText: "txt"
        case .swift: "swift"
        case .python: "py"
        case .javascript: "js"
        case .typescript: "ts"
        case .json: "json"
        case .yaml: "yaml"
        case .shell: "sh"
        case .html: "html"
        case .css: "css"
        case .sql: "sql"
        }
    }

    /// The language name after the opening fence of a Markdown code block, for example `swift`.
    var fenceLanguage: String {
        switch self {
        case .markdown: "markdown"
        case .plainText: "text"
        case .javascript: "javascript"
        case .typescript: "typescript"
        case .shell: "sh"
        default: fileExtension
        }
    }

    /// Every file extension that's read as this format.
    var importedFileExtensions: [String] {
        switch self {
        case .markdown: ["md", "markdown", "mdown", "mkd"]
        case .plainText: ["txt", "text", "prompt"]
        case .swift: ["swift"]
        case .python: ["py", "pyw"]
        case .javascript: ["js", "mjs", "cjs", "jsx"]
        case .typescript: ["ts", "mts", "cts", "tsx"]
        case .json: ["json", "jsonc"]
        case .yaml: ["yaml", "yml"]
        case .shell: ["sh", "bash", "zsh", "command"]
        case .html: ["html", "htm", "xhtml"]
        case .css: ["css"]
        case .sql: ["sql"]
        }
    }

    /// Derives the format from a file extension, falling back to plain text.
    init(fileExtension: String) {
        let lowercased = fileExtension.lowercased()
        self = Self.allCases.first { $0.importedFileExtensions.contains(lowercased) } ?? .plainText
    }
}
