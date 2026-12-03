//
//  ThemeThumbnail.swift
//  PromptBuddy
//

import SwiftUI

/// A miniature PromptBuddy window drawn in the colors of a theme.
struct ThemeThumbnail: View {
    let palette: ThemePalette

    var body: some View {
        HStack(alignment: .top, spacing: 6) {
            VStack(alignment: .leading, spacing: 5) {
                Capsule().fill(palette.accent).frame(width: 28, height: 5)
                ForEach(0..<3, id: \.self) { _ in
                    Capsule().fill(.secondary.opacity(0.35)).frame(width: 22, height: 4)
                }
            }
            .padding(6)
            .frame(maxHeight: .infinity, alignment: .top)
            .background(.regularMaterial, in: .rect(cornerRadius: 7))

            VStack(alignment: .leading, spacing: 5) {
                Capsule().fill(palette.heading).frame(width: 44, height: 5)
                HStack(spacing: 3) {
                    Capsule().fill(.secondary.opacity(0.4)).frame(width: 26, height: 4)
                    Capsule().fill(palette.placeholder).frame(width: 22, height: 4)
                }
                HStack(spacing: 3) {
                    Circle().fill(palette.listMarker).frame(width: 4, height: 4)
                    Capsule().fill(.secondary.opacity(0.4)).frame(width: 38, height: 4)
                }
                HStack(spacing: 3) {
                    Circle().fill(palette.listMarker).frame(width: 4, height: 4)
                    Capsule().fill(.secondary.opacity(0.4)).frame(width: 30, height: 4)
                }
                Capsule().fill(palette.inlineCode).frame(width: 34, height: 4)
            }
            .padding(6)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(.background.opacity(0.7), in: .rect(cornerRadius: 7))
        }
        .padding(6)
        .frame(height: 86)
        .background {
            ThemeBackground(palette: palette, opacity: 0.45)
        }
        .clipShape(.rect(cornerRadius: 10))
        .accessibilityHidden(true)
    }
}

#Preview {
    VStack {
        ForEach(AppTheme.allCases) { theme in
            ThemeThumbnail(palette: theme.palette)
        }
    }
    .padding()
    .frame(width: 200)
}
