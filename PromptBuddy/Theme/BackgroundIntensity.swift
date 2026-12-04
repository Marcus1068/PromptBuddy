//
//  BackgroundIntensity.swift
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

/// How strongly the theme colors show through the window background.
nonisolated enum BackgroundIntensity: String, CaseIterable, Identifiable, Sendable {
    case off, subtle, vivid

    var id: Self { self }

    var displayName: String {
        switch self {
        case .off: String(localized: "Aus")
        case .subtle: String(localized: "Dezent")
        case .vivid: String(localized: "Kräftig")
        }
    }

    /// Opacity of the theme colors over the window background.
    var opacity: Double {
        switch self {
        case .off: 0
        case .subtle: 0.22
        case .vivid: 0.38
        }
    }
}
