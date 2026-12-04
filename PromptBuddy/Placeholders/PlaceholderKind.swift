//
//  PlaceholderKind.swift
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

/// What a placeholder probably asks for, guessed from its name. Decides which input field is shown.
nonisolated enum PlaceholderKind: Equatable, Sendable {
    /// A file or folder: the field gets a "choose" button and accepts files dropped from Finder.
    case path
    /// A web address: the field checks the input.
    case url
    /// A number, such as an amount: iPhone and iPad show a keyboard with digits.
    case number
    case text

    private static let pathWords: Set<String> = [
        "path", "pfad", "file", "datei", "folder", "ordner", "directory", "dir", "verzeichnis"
    ]
    private static let urlWords: Set<String> = ["url", "link", "website", "webseite", "homepage", "uri"]
    private static let numberWords: Set<String> = [
        "anzahl", "zahl", "nummer", "number", "count", "menge", "amount", "jahr", "year"
    ]

    /// Looks at the words of the name, so "ISO path", "Projekt-Ordner", "file_name" and "Seitenzahl" are recognized.
    init(name: String) {
        let words = name.lowercased()
            .split { !$0.isLetter && !$0.isNumber }
            .map(String.init)
        let compound = name.lowercased()
        if words.contains(where: Self.urlWords.contains) {
            self = .url
        } else if words.contains(where: Self.pathWords.contains)
                    || Self.pathWords.contains(where: { $0.count > 3 && compound.hasSuffix($0) }) {
            self = .path
        } else if words.contains(where: Self.numberWords.contains)
                    || Self.numberWords.contains(where: { $0.count > 3 && compound.hasSuffix($0) }) {
            self = .number
        } else {
            self = .text
        }
    }

    /// Whether `value` looks like a usable web address. Empty input counts as valid.
    static func isValidURL(_ value: String) -> Bool {
        let trimmed = value.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return true }
        guard let url = URL(string: trimmed), let scheme = url.scheme?.lowercased() else { return false }
        return ["http", "https", "ftp", "mailto", "file"].contains(scheme) && (scheme == "mailto" || url.host() != nil)
    }
}
