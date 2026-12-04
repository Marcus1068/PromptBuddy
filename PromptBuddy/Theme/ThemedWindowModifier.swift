//
//  ThemedWindowModifier.swift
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

/// Applies the chosen theme to a window: tint, color scheme and background.
struct ThemedWindowModifier: ViewModifier {
    @Environment(ThemeStore.self) private var themeStore

    func body(content: Content) -> some View {
        content
            .tint(themeStore.palette.accent)
            .preferredColorScheme(themeStore.appearance.colorScheme)
            .animation(.smooth, value: themeStore.theme)
            .animation(.smooth, value: themeStore.backgroundIntensity)
    }
}

extension View {
    /// Applies the theme from the environment's `ThemeStore`.
    func themedWindow() -> some View {
        modifier(ThemedWindowModifier())
    }
}
