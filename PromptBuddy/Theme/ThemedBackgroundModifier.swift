//
//  ThemedBackgroundModifier.swift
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

/// Lays the theme gradient behind a scrolling view such as a form or list, whose own background would hide it.
struct ThemedBackgroundModifier: ViewModifier {
    @Environment(ThemeStore.self) private var themeStore

    func body(content: Content) -> some View {
        content
            .scrollContentBackground(.hidden)
            .background {
                ThemeBackground(palette: themeStore.palette, opacity: themeStore.backgroundIntensity.opacity)
            }
    }
}

extension View {
    /// Shows the theme gradient behind this view, using the intensity from Settings.
    func themedBackground() -> some View {
        modifier(ThemedBackgroundModifier())
    }
}
