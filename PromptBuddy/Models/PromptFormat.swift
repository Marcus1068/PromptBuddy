//
//  PromptFormat.swift
//  PromptBuddy
//

import Foundation

/// The text format a prompt is written in. Controls syntax highlighting and the export file extension.
nonisolated enum PromptFormat: String, CaseIterable, Identifiable, Codable, Sendable {
    case markdown
    case plainText

    var id: Self { self }

    /// Short, user-facing name of the format.
    var displayName: String {
        switch self {
        case .markdown: "Markdown"
        case .plainText: "Text"
        }
    }

    /// File extension used when exporting a prompt in this format.
    var fileExtension: String {
        switch self {
        case .markdown: "md"
        case .plainText: "txt"
        }
    }

    /// Derives the format from a file extension, falling back to plain text.
    init(fileExtension: String) {
        switch fileExtension.lowercased() {
        case "md", "markdown", "mdown", "mkd":
            self = .markdown
        default:
            self = .plainText
        }
    }
}
