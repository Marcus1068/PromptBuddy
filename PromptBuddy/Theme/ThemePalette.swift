//
//  ThemePalette.swift
//  PromptBuddy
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
