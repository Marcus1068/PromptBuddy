//
//  AppTheme+Palette.swift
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

extension AppTheme {
    /// The colors of this theme. Highlight colors are system colors, so they adapt to light and dark mode.
    nonisolated var palette: ThemePalette {
        switch self {
        case .system:
            ThemePalette(
                accent: .accentColor,
                background: [.accentColor, .gray, .accentColor],
                backgroundStrength: 0.5,
                heading: .blue, listMarker: .orange, inlineCode: .pink, codeBlock: .teal,
                blockquote: .green, link: .indigo, placeholder: .purple
            )
        case .aurora:
            ThemePalette(
                accent: Color(red: 0.36, green: 0.40, blue: 0.96),
                background: [
                    Color(red: 0.10, green: 0.75, blue: 0.70),
                    Color(red: 0.35, green: 0.35, blue: 0.95),
                    Color(red: 0.80, green: 0.35, blue: 0.90)
                ],
                heading: .indigo, listMarker: .teal, inlineCode: .pink, codeBlock: .teal,
                blockquote: .mint, link: .blue, placeholder: .purple
            )
        case .ocean:
            ThemePalette(
                accent: Color(red: 0.00, green: 0.48, blue: 0.85),
                background: [
                    Color(red: 0.00, green: 0.55, blue: 0.85),
                    Color(red: 0.00, green: 0.78, blue: 0.80),
                    Color(red: 0.15, green: 0.30, blue: 0.72)
                ],
                heading: .blue, listMarker: .cyan, inlineCode: .indigo, codeBlock: .teal,
                blockquote: .mint, link: .blue, placeholder: .orange
            )
        case .sunset:
            ThemePalette(
                accent: Color(red: 0.95, green: 0.42, blue: 0.25),
                background: [
                    Color(red: 1.00, green: 0.58, blue: 0.25),
                    Color(red: 0.95, green: 0.30, blue: 0.45),
                    Color(red: 0.65, green: 0.25, blue: 0.65)
                ],
                heading: .orange, listMarker: .pink, inlineCode: .red, codeBlock: .brown,
                blockquote: .purple, link: .pink, placeholder: .indigo
            )
        case .forest:
            ThemePalette(
                accent: Color(red: 0.16, green: 0.58, blue: 0.36),
                background: [
                    Color(red: 0.15, green: 0.55, blue: 0.35),
                    Color(red: 0.50, green: 0.75, blue: 0.40),
                    Color(red: 0.10, green: 0.45, blue: 0.48)
                ],
                heading: .green, listMarker: .mint, inlineCode: .brown, codeBlock: .teal,
                blockquote: .green, link: .teal, placeholder: .orange
            )
        case .lavender:
            ThemePalette(
                accent: Color(red: 0.58, green: 0.40, blue: 0.90),
                background: [
                    Color(red: 0.62, green: 0.45, blue: 0.95),
                    Color(red: 0.92, green: 0.55, blue: 0.80),
                    Color(red: 0.45, green: 0.50, blue: 0.95)
                ],
                heading: .purple, listMarker: .pink, inlineCode: .indigo, codeBlock: .purple,
                blockquote: .pink, link: .indigo, placeholder: .teal
            )
        case .graphite:
            ThemePalette(
                accent: Color(red: 0.42, green: 0.47, blue: 0.55),
                background: [
                    Color(red: 0.35, green: 0.38, blue: 0.42),
                    Color(red: 0.58, green: 0.60, blue: 0.64),
                    Color(red: 0.25, green: 0.27, blue: 0.30)
                ],
                heading: .primary, listMarker: .gray, inlineCode: .orange, codeBlock: .secondary,
                blockquote: .gray, link: .blue, placeholder: .orange
            )
        }
    }
}
