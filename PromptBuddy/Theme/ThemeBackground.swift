//
//  ThemeBackground.swift
//  PromptBuddy
//

import SwiftUI

/// A soft mesh gradient of the theme colors over the normal window background.
struct ThemeBackground: View {
    let palette: ThemePalette
    let opacity: Double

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

    /// Spreads the three theme colors over the nine mesh points, fading towards the bottom right.
    private var meshColors: [Color] {
        let colors = palette.background + Array(repeating: Color.gray, count: max(0, 3 - palette.background.count))
        let (first, second, third) = (colors[0], colors[1], colors[2])
        let pattern = [first, second, third, second, first, third, third, second, first]
        let fades = [1.0, 0.8, 0.9, 0.7, 0.45, 0.6, 0.55, 0.35, 0.25]
        return zip(pattern, fades).map { color, fade in color.opacity(opacity * fade) }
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
