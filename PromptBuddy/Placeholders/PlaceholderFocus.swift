//
//  PlaceholderFocus.swift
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

/// Where the focus goes when Return is pressed in a placeholder field.
nonisolated enum PlaceholderFocus {
    /// The placeholder after `name`, or `nil` after the last one, which hides the keyboard.
    static func name(after name: String, in names: [String]) -> String? {
        guard let index = names.firstIndex(of: name), names.indices.contains(index + 1) else { return nil }
        return names[index + 1]
    }
}
