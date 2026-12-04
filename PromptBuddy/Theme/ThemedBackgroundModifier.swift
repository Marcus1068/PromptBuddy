//
//  ThemedBackgroundModifier.swift
//  PromptBuddy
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
