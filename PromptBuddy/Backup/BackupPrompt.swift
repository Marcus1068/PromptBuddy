//
//  BackupPrompt.swift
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

/// A prompt in a backup. `id` only exists inside the backup, so sequence steps can refer to it.
nonisolated struct BackupPrompt: Codable, Equatable, Sendable {
    var id: UUID
    var title: String
    var content: String
    var format: PromptFormat
    var isFavorite: Bool
    var useCount: Int
    var createdAt: Date
    var updatedAt: Date
    var lastUsedAt: Date?
    /// Tag names.
    var tags: [String]

    /// Identifies the same prompt across libraries: equal title and text, ignoring surrounding whitespace.
    var duplicateKey: String {
        Self.duplicateKey(title: title, content: content)
    }

    static func duplicateKey(title: String, content: String) -> String {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let content = content.replacing("\r\n", with: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        return title + "\u{1F}" + content
    }
}
