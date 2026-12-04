//
//  ThemeStore.swift
//  PromptBuddy
//

import SwiftUI

/// The appearance settings, saved in `UserDefaults`.
@MainActor
@Observable
final class ThemeStore {
    var theme: AppTheme {
        didSet { defaults.set(theme.rawValue, forKey: Keys.theme) }
    }

    var appearance: AppearanceMode {
        didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) }
    }

    var backgroundIntensity: BackgroundIntensity {
        didSet { defaults.set(backgroundIntensity.rawValue, forKey: Keys.backgroundIntensity) }
    }

    var usesMonospacedFont: Bool {
        didSet { defaults.set(usesMonospacedFont, forKey: Keys.usesMonospacedFont) }
    }

    var isHighlightingEnabled: Bool {
        didSet { defaults.set(isHighlightingEnabled, forKey: Keys.isHighlightingEnabled) }
    }
    /// Whether `<Name>` counts as a placeholder. Read by `PlaceholderSettings` everywhere else.
    var recognizesAngleBracketPlaceholders: Bool {
        didSet {
            defaults.set(recognizesAngleBracketPlaceholders, forKey: PlaceholderSettings.recognizesAngleBracketsKey)
        }
    }

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        theme = defaults.string(forKey: Keys.theme).flatMap(AppTheme.init(rawValue:)) ?? .aurora
        appearance = defaults.string(forKey: Keys.appearance).flatMap(AppearanceMode.init(rawValue:)) ?? .system
        backgroundIntensity = defaults.string(forKey: Keys.backgroundIntensity)
            .flatMap(BackgroundIntensity.init(rawValue:)) ?? .subtle
        usesMonospacedFont = defaults.object(forKey: Keys.usesMonospacedFont) as? Bool ?? true
        isHighlightingEnabled = defaults.object(forKey: Keys.isHighlightingEnabled) as? Bool ?? true
        recognizesAngleBracketPlaceholders = defaults.object(
            forKey: PlaceholderSettings.recognizesAngleBracketsKey
        ) as? Bool ?? true
    }

    var palette: ThemePalette { theme.palette }

    var highlightStyle: HighlightStyle {
        HighlightStyle(
            palette: palette,
            usesMonospacedFont: usesMonospacedFont,
            isEnabled: isHighlightingEnabled,
            recognizesAngleBracketPlaceholders: recognizesAngleBracketPlaceholders
        )
    }

    /// Restores all appearance settings to their defaults.
    func reset() {
        theme = .aurora
        appearance = .system
        backgroundIntensity = .subtle
        usesMonospacedFont = true
        isHighlightingEnabled = true
    }

    private enum Keys {
        static let theme = "appearance.theme"
        static let appearance = "appearance.mode"
        static let backgroundIntensity = "appearance.backgroundIntensity"
        static let usesMonospacedFont = "editor.usesMonospacedFont"
        static let isHighlightingEnabled = "editor.isHighlightingEnabled"
    }
}
