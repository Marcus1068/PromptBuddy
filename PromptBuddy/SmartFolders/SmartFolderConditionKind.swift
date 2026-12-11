//
//  SmartFolderConditionKind.swift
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

/// What a smart folder condition checks. The raw values are stored in iCloud: never rename one.
nonisolated enum SmartFolderConditionKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case tag
    case format
    case favorite
    case usedWithinDays
    case notUsedWithinDays
    case usedAtLeast
    case modifiedWithinDays
    case createdWithinDays
    case containsText

    var id: Self { self }

    var displayName: String {
        switch self {
        case .tag: String(localized: "Hat das Tag")
        case .format: String(localized: "Format ist")
        case .favorite: String(localized: "Ist Favorit")
        case .usedWithinDays: String(localized: "Benutzt in den letzten Tagen")
        case .notUsedWithinDays: String(localized: "Nicht benutzt seit Tagen")
        case .usedAtLeast: String(localized: "Mindestens so oft benutzt")
        case .modifiedWithinDays: String(localized: "Geändert in den letzten Tagen")
        case .createdWithinDays: String(localized: "Erstellt in den letzten Tagen")
        case .containsText: String(localized: "Enthält den Text")
        }
    }

    /// Whether the condition has a number, and what it counts.
    var usesNumber: Bool {
        switch self {
        case .usedWithinDays, .notUsedWithinDays, .usedAtLeast, .modifiedWithinDays, .createdWithinDays: true
        case .tag, .format, .favorite, .containsText: false
        }
    }

    /// Whether the condition has a text: a tag name or a search text.
    var usesText: Bool {
        self == .tag || self == .containsText
    }
}
