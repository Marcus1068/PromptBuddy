//
//  SmartFolder.swift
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

/// A saved search shown in the sidebar, such as "tag Swift and used in the last 30 days".
///
/// Smart folders are stored in iCloud key-value storage, not in the database, so they need no change to the
/// synced data model.
struct SmartFolder: Codable, Hashable, Identifiable, Sendable {
    /// Symbols to choose from in the editor.
    static let symbolNames = [
        "folder.badge.gearshape", "sparkles", "star", "clock", "tag", "chevron.left.forwardslash.chevron.right",
        "text.bubble", "flame", "bookmark", "flag", "lightbulb", "briefcase"
    ]

    var id = UUID()
    var name: String
    var symbolName = Self.symbolNames[0]
    /// `true`: a prompt needs every condition. `false`: one is enough.
    var matchesAll = true
    var conditions: [SmartFolderCondition] = []
    var createdAt = Date.now

    init(name: String, symbolName: String = Self.symbolNames[0], matchesAll: Bool = true,
         conditions: [SmartFolderCondition] = []) {
        self.name = name
        self.symbolName = symbolName
        self.matchesAll = matchesAll
        self.conditions = conditions
    }

    /// The name, or a placeholder for an empty one.
    var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? String(localized: "Intelligenter Ordner") : trimmed
    }

    /// Whether `prompt` belongs in the folder. Prompts in the trash never do; without conditions every other does.
    func matches(_ prompt: Prompt, now: Date = .now) -> Bool {
        guard !prompt.isTrashed else { return false }
        guard !conditions.isEmpty else { return true }
        return matchesAll
            ? conditions.allSatisfy { $0.matches(prompt, now: now) }
            : conditions.contains { $0.matches(prompt, now: now) }
    }

    /// Replaces a tag name in the conditions after the tag was renamed or merged.
    mutating func renameTag(from oldName: String, to newName: String) -> Bool {
        let oldKey = TagNameNormalizer.key(for: oldName)
        var changed = false
        for index in conditions.indices
        where conditions[index].kind == .tag && TagNameNormalizer.key(for: conditions[index].text) == oldKey {
            conditions[index].text = newName
            changed = true
        }
        return changed
    }
}
