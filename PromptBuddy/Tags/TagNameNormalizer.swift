//
//  TagNameNormalizer.swift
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

/// Cleans up tag names that users type, so "#SwiftUI ", "swiftui" and "SwiftUI" end up as the same tag.
nonisolated enum TagNameNormalizer {
    /// Trims whitespace, removes leading `#` characters and collapses inner whitespace.
    static func normalize(_ rawName: String) -> String {
        var name = Substring(rawName.trimmingCharacters(in: .whitespacesAndNewlines))
        while name.first == "#" {
            name = name.dropFirst()
        }
        return name.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// Case- and diacritic-insensitive comparison key for a tag name.
    static func key(for name: String) -> String {
        normalize(name).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }

    /// Splits comma-separated input into normalized, non-empty tag names without duplicates.
    static func split(_ input: String) -> [String] {
        var seenKeys = Set<String>()
        var names: [String] = []
        for part in input.split(separator: ",") {
            let name = normalize(String(part))
            guard !name.isEmpty, seenKeys.insert(key(for: name)).inserted else { continue }
            names.append(name)
        }
        return names
    }
}
