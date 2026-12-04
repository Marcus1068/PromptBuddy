//
//  ThemedColumnBackgroundModifier.swift
//  PromptBuddy
//

import SwiftUI

/// The theme gradient as the background of a navigation column. On iPhone and iPad it is the column's container
/// background, so it also covers the page iPhone pushes for the column when the split view collapses into one stack.
/// The Mac has no such container background and draws it behind the column.
struct ThemedColumnBackgroundModifier: ViewModifier {
    @Environment(ThemeStore.self) private var themeStore

    func body(content: Content) -> some View {
        #if os(iOS)
        content.containerBackground(for: .navigation) {
            gradient
        }
        #else
        content.background {
            gradient
        }
        #endif
    }

    private var gradient: ThemeBackground {
        ThemeBackground(palette: themeStore.palette, opacity: themeStore.backgroundIntensity.opacity)
    }
}

extension View {
    /// Shows the theme gradient behind this navigation column.
    func themedColumnBackground() -> some View {
        modifier(ThemedColumnBackgroundModifier())
    }
}
