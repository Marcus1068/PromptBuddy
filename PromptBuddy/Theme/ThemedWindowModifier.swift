//
//  ThemedWindowModifier.swift
//  PromptBuddy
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
