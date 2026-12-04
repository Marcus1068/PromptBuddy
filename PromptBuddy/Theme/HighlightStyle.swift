//
//  HighlightStyle.swift
//  PromptBuddy
//

import SwiftUI

/// Everything `MarkdownHighlighter` needs to color a prompt.
nonisolated struct HighlightStyle: Equatable, Sendable {
    var palette: ThemePalette
    /// Whether Markdown uses a monospaced font.
    var usesMonospacedFont: Bool
    /// Whether Markdown syntax is colored at all.
    var isEnabled: Bool
    /// Whether `<Name>` is colored as a placeholder.
    var recognizesAngleBracketPlaceholders = true

    static let standard = HighlightStyle(palette: AppTheme.system.palette, usesMonospacedFont: true, isEnabled: true)
}
