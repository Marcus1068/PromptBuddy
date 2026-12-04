//
//  ThemeBackground.swift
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

/// A soft mesh gradient of the theme colors over the normal window background.
struct ThemeBackground: View {
    let palette: ThemePalette
    let opacity: Double
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            Rectangle()
                .fill(.background)
            if opacity > 0 {
                MeshGradient(
                    width: 3,
                    height: 3,
                    points: [
                        [0, 0], [0.5, 0], [1, 0],
                        [0, 0.5], [0.6, 0.45], [1, 0.5],
                        [0, 1], [0.5, 1], [1, 1]
                    ],
                    colors: meshColors
                )
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    /// Colors fade more on a dark background, so they get a little more strength there.
    private var effectiveOpacity: Double {
        let darkModeBoost = colorScheme == .dark ? 1.3 : 1
        return min(1, opacity * palette.backgroundStrength * darkModeBoost)
    }

    /// Spreads the three theme colors over the nine mesh points, fading towards the bottom right.
    private var meshColors: [Color] {
        let colors = palette.background + Array(repeating: Color.gray, count: max(0, 3 - palette.background.count))
        let (first, second, third) = (colors[0], colors[1], colors[2])
        let pattern = [first, second, third, second, first, third, third, second, first]
        let fades = [1.0, 0.8, 0.9, 0.7, 0.45, 0.6, 0.55, 0.35, 0.25]
        return zip(pattern, fades).map { color, fade in color.opacity(effectiveOpacity * fade) }
    }
}

#Preview {
    HStack(spacing: 0) {
        ForEach(AppTheme.allCases) { theme in
            ThemeBackground(palette: theme.palette, opacity: BackgroundIntensity.vivid.opacity)
        }
    }
    .frame(width: 700, height: 200)
}
