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
