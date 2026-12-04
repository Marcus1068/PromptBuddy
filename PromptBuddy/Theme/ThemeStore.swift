//
//  ThemeStore.swift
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
