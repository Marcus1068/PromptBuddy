//
//  PlaceholderMatch.swift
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

/// One occurrence of a placeholder in a text.
nonisolated struct PlaceholderMatch: Equatable, Sendable {
    /// The range of the whole placeholder, including `{{ }}` or `< >`.
    let range: Range<String.Index>
    /// The name without brackets and surrounding whitespace.
    let name: String
    let syntax: PlaceholderSyntax
    /// The default value of `{{Name=Wert}}`.
    var defaultValue: String?
    /// The options of `{{Name:a|b|c}}`.
    var options: [String] = []

    /// The name with its default value and options.
    var definition: PlaceholderDefinition {
        PlaceholderDefinition(name: name, defaultValue: defaultValue, options: options)
    }
}
