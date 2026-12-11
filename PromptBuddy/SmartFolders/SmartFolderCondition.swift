//
//  SmartFolderCondition.swift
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

/// One rule of a smart folder, such as "has the tag Swift" or "used in the last 30 days".
///
/// Every kind keeps its values in the same fields, so the rule editor can switch the kind without losing them.
struct SmartFolderCondition: Codable, Hashable, Identifiable, Sendable {
    /// The `format` value that matches every code language.
    static let anyCodeFormat = "anyCode"

    var id = UUID()
    var kind: SmartFolderConditionKind
    /// The tag name for `.tag`, the search text for `.containsText`.
    var text = ""
    /// Days for the date kinds, uses for `.usedAtLeast`.
    var number = 30
    /// `anyCodeFormat` or a `PromptFormat` raw value, for `.format`.
    var format = Self.anyCodeFormat

    init(kind: SmartFolderConditionKind, text: String = "", number: Int = 30, format: String = Self.anyCodeFormat) {
        self.kind = kind
        self.text = text
        self.number = number
        self.format = format
    }

    /// Whether `prompt` meets this condition. An empty tag or search text matches nothing.
    func matches(_ prompt: Prompt, now: Date, calendar: Calendar = .current) -> Bool {
        switch kind {
        case .tag:
            let key = TagNameNormalizer.key(for: text)
            return !key.isEmpty && (prompt.tags ?? []).contains { $0.normalizedKey == key }
        case .format:
            return format == Self.anyCodeFormat ? prompt.format.isCode : prompt.formatRawValue == format
        case .favorite:
            return prompt.isFavorite
        case .usedWithinDays:
            return prompt.lastUsedAt.map { $0 >= start(now: now, calendar: calendar) } ?? false
        case .notUsedWithinDays:
            return prompt.lastUsedAt.map { $0 < start(now: now, calendar: calendar) } ?? true
        case .usedAtLeast:
            return prompt.useCount >= number
        case .modifiedWithinDays:
            return prompt.updatedAt >= start(now: now, calendar: calendar)
        case .createdWithinDays:
            return prompt.createdAt >= start(now: now, calendar: calendar)
        case .containsText:
            let query = text.trimmingCharacters(in: .whitespacesAndNewlines)
            return !query.isEmpty && PromptFilter.matchesSearch(prompt, query: query)
        }
    }

    private func start(now: Date, calendar: Calendar) -> Date {
        calendar.date(byAdding: .day, value: -max(number, 0), to: now) ?? now
    }
}
