//
//  PromptSortOrder.swift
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

/// The ways the prompt list can be sorted.
nonisolated enum PromptSortOrder: String, CaseIterable, Identifiable, Sendable {
    case updated
    case created
    case title
    case lastUsed
    case useCount

    var id: Self { self }

    var displayName: String {
        switch self {
        case .updated: String(localized: "Zuletzt geändert")
        case .created: String(localized: "Erstellt am")
        case .title: String(localized: "Titel")
        case .lastUsed: String(localized: "Zuletzt verwendet")
        case .useCount: String(localized: "Häufigkeit")
        }
    }
}
