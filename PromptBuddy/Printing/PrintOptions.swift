//
//  PrintOptions.swift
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

/// The print options the user picks in the PromptBuddy section of the Print panel. They are kept for the next time.
@MainActor
@Observable
final class PrintOptions {
    var includesDetails: Bool {
        didSet { store(includesDetails, forKey: Keys.includesDetails) }
    }
    var highlightsPlaceholders: Bool {
        didSet { store(highlightsPlaceholders, forKey: Keys.highlightsPlaceholders) }
    }
    var startsStepsOnNewPage: Bool {
        didSet { store(startsStepsOnNewPage, forKey: Keys.startsStepsOnNewPage) }
    }

    /// Called after any option changes, so the print preview can be updated.
    @ObservationIgnored var onChange: (() -> Void)?
    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let standard = PrintLayoutOptions()
        includesDetails = defaults.object(forKey: Keys.includesDetails) as? Bool ?? standard.includesDetails
        highlightsPlaceholders = defaults.object(forKey: Keys.highlightsPlaceholders) as? Bool
            ?? standard.highlightsPlaceholders
        startsStepsOnNewPage = defaults.object(forKey: Keys.startsStepsOnNewPage) as? Bool
            ?? standard.startsStepsOnNewPage
    }

    /// The options for laying out the printout, including the placeholder setting of the editor.
    var layoutOptions: PrintLayoutOptions {
        PrintLayoutOptions(
            includesDetails: includesDetails,
            highlightsPlaceholders: highlightsPlaceholders,
            startsStepsOnNewPage: startsStepsOnNewPage,
            recognizesAngleBrackets: defaults.object(forKey: PlaceholderSettings.recognizesAngleBracketsKey) as? Bool
                ?? true
        )
    }

    private func store(_ value: Bool, forKey key: String) {
        defaults.set(value, forKey: key)
        onChange?()
    }

    private enum Keys {
        static let includesDetails = "print.includesDetails"
        static let highlightsPlaceholders = "print.highlightsPlaceholders"
        static let startsStepsOnNewPage = "print.startsStepsOnNewPage"
    }
}
