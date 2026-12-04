//
//  ThemeTests.swift
//  PromptBuddyTests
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

import Foundation
import SwiftUI
import Testing
@testable import PromptBuddy

@MainActor
struct ThemeTests {
    /// A fresh, empty defaults domain for each test.
    private func makeDefaults() -> UserDefaults {
        let suiteName = "ThemeTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }

    @Test func defaultsWithoutStoredValues() {
        let store = ThemeStore(defaults: makeDefaults())
        #expect(store.theme == .aurora)
        #expect(store.appearance == .system)
        #expect(store.backgroundIntensity == .subtle)
        #expect(store.usesMonospacedFont)
        #expect(store.isHighlightingEnabled)
    }

    @Test func settingsArePersisted() {
        let defaults = makeDefaults()
        let store = ThemeStore(defaults: defaults)
        store.theme = .sunset
        store.appearance = .dark
        store.backgroundIntensity = .vivid
        store.usesMonospacedFont = false
        store.isHighlightingEnabled = false

        let reloaded = ThemeStore(defaults: defaults)
        #expect(reloaded.theme == .sunset)
        #expect(reloaded.appearance == .dark)
        #expect(reloaded.backgroundIntensity == .vivid)
        #expect(!reloaded.usesMonospacedFont)
        #expect(!reloaded.isHighlightingEnabled)
    }

    @Test func unknownStoredThemeFallsBackToDefault() {
        let defaults = makeDefaults()
        defaults.set("neon", forKey: "appearance.theme")
        #expect(ThemeStore(defaults: defaults).theme == .aurora)
    }

    @Test func resetRestoresDefaults() {
        let store = ThemeStore(defaults: makeDefaults())
        store.theme = .graphite
        store.backgroundIntensity = .off
        store.reset()
        #expect(store.theme == .aurora)
        #expect(store.backgroundIntensity == .subtle)
    }

    @Test func highlightStyleFollowsSettings() {
        let store = ThemeStore(defaults: makeDefaults())
        store.theme = .forest
        store.usesMonospacedFont = false
        #expect(store.highlightStyle.palette == AppTheme.forest.palette)
        #expect(!store.highlightStyle.usesMonospacedFont)
    }

    @Test func everyThemeHasThreeBackgroundColors() {
        for theme in AppTheme.allCases {
            #expect(theme.palette.background.count == 3, "\(theme)")
        }
    }

    @Test func backgroundIntensityIncreases() {
        #expect(BackgroundIntensity.off.opacity == 0)
        #expect(BackgroundIntensity.subtle.opacity < BackgroundIntensity.vivid.opacity)
    }

    @Test func headingUsesThemeColor() {
        let style = HighlightStyle(palette: AppTheme.sunset.palette, usesMonospacedFont: true, isEnabled: true)
        let text = MarkdownHighlighter.highlighted("# Titel", format: .markdown, style: style)
        #expect(text.runs.contains { $0.foregroundColor == AppTheme.sunset.palette.heading })
    }

    @Test func disabledHighlightingLeavesTextUncolored() {
        let style = HighlightStyle(palette: AppTheme.sunset.palette, usesMonospacedFont: true, isEnabled: false)
        let text = MarkdownHighlighter.highlighted("# Titel {{Name}}", format: .markdown, style: style)
        #expect(text.runs.allSatisfy { $0.foregroundColor == nil })
    }
}
