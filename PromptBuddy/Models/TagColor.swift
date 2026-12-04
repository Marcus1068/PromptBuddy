//
//  TagColor.swift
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

/// The colors a tag can have.
nonisolated enum TagColor: String, CaseIterable, Identifiable, Sendable {
    case red, orange, yellow, green, mint, teal, blue, indigo, purple, pink, gray

    var id: Self { self }

    var color: Color {
        switch self {
        case .red: .red
        case .orange: .orange
        case .yellow: .yellow
        case .green: .green
        case .mint: .mint
        case .teal: .teal
        case .blue: .blue
        case .indigo: .indigo
        case .purple: .purple
        case .pink: .pink
        case .gray: .gray
        }
    }

    var displayName: String {
        switch self {
        case .red: String(localized: "Rot")
        case .orange: String(localized: "Orange")
        case .yellow: String(localized: "Gelb")
        case .green: String(localized: "Grün")
        case .mint: String(localized: "Mint")
        case .teal: String(localized: "Türkis")
        case .blue: String(localized: "Blau")
        case .indigo: String(localized: "Indigo")
        case .purple: String(localized: "Violett")
        case .pink: String(localized: "Pink")
        case .gray: String(localized: "Grau")
        }
    }

    /// A stable color for a tag name, so the same tag gets the same color on every device.
    static func suggested(for key: String) -> TagColor {
        let palette = allCases.filter { $0 != .gray }
        let sum = key.unicodeScalars.reduce(0) { $0 &+ Int($1.value) }
        return palette[sum % palette.count]
    }
}
