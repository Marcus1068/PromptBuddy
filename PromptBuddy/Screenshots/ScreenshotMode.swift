//
//  ScreenshotMode.swift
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

import Foundation

/// A mode for App Store screenshots, only in debug builds: launched with `-PromptBuddyScreenshots <scene>`, the app
/// shows a demo library in memory with its own settings. It never touches the real library, iCloud, the widgets,
/// Spotlight or the user's settings.
nonisolated enum ScreenshotMode {
    static let argument = "-PromptBuddyScreenshots"
    /// The size of the main window in points. On a Retina display its picture is 2560 × 1600 pixels.
    static let windowSize = CGSize(width: 1280, height: 800)

    /// The scene to show, or `nil` in a normal launch and always in release builds.
    static var scene: ScreenshotScene? {
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: argument), arguments.indices.contains(index + 1) else { return nil }
        return ScreenshotScene(rawValue: arguments[index + 1])
        #else
        nil
        #endif
    }

    static var isActive: Bool {
        scene != nil
    }

    /// Settings that start empty on every launch, so screenshots never depend on or change the user's settings.
    static func makeDefaults() -> UserDefaults {
        let name = "de.marcus-deuss.PromptBuddy.Screenshots"
        let defaults = UserDefaults(suiteName: name) ?? .standard
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    /// Whether the demo content should be German, following the language the app runs in.
    static var usesGerman: Bool {
        Bundle.main.preferredLocalizations.first?.hasPrefix("de") ?? true
    }
}
