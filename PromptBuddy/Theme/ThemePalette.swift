//
//  ThemePalette.swift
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

/// All colors of a theme: accent, window background and Markdown highlighting.
nonisolated struct ThemePalette: Equatable, Sendable {
    /// Tint for buttons, selection and icons. `Color.accentColor` follows the system setting.
    var accent: Color
    /// Three colors blended into the window background.
    var background: [Color]
    /// How strongly the background colors show, relative to the chosen intensity. Lower for quiet themes.
    var backgroundStrength: Double = 1

    var heading: Color
    var listMarker: Color
    var inlineCode: Color
    var codeBlock: Color
    var blockquote: Color
    var link: Color
    var placeholder: Color
}
