//
//  AppTheme.swift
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

import SwiftUI

/// The color themes the user can choose in Settings.
nonisolated enum AppTheme: String, CaseIterable, Identifiable, Sendable {
    case system, aurora, ocean, sunset, forest, lavender, graphite

    var id: Self { self }

    var displayName: String {
        switch self {
        case .system: String(localized: "System")
        case .aurora: String(localized: "Polarlicht")
        case .ocean: String(localized: "Ozean")
        case .sunset: String(localized: "Abendrot")
        case .forest: String(localized: "Wald")
        case .lavender: String(localized: "Lavendel")
        case .graphite: String(localized: "Graphit")
        }
    }

    /// A short description shown in Settings.
    var summary: String {
        switch self {
        case .system: String(localized: "Folgt der Akzentfarbe von macOS")
        case .aurora: String(localized: "Türkis, Indigo und Magenta")
        case .ocean: String(localized: "Tiefes Blau und Lagune")
        case .sunset: String(localized: "Warmes Orange und Koralle")
        case .forest: String(localized: "Moos, Salbei und Petrol")
        case .lavender: String(localized: "Flieder und Rosa")
        case .graphite: String(localized: "Ruhige Grautöne")
        }
    }
}
