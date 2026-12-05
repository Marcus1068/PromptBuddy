//
//  PlaceholderDefinition.swift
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

/// What a `{{…}}` placeholder declares besides its name:
///
/// - `{{Name}}`: free input,
/// - `{{Name=Wert}}`: free input that starts with a default value,
/// - `{{Name:a|b|c}}`: a choice between fixed options, the first one preselected.
///
/// `{{>Titel}}` is no placeholder but a snippet, see ``SnippetExpander``.
nonisolated struct PlaceholderDefinition: Equatable, Sendable {
    let name: String
    var defaultValue: String?
    var options: [String] = []

    /// Parses the text between the braces. Returns `nil` for snippets and empty names.
    init?(braceContent: some StringProtocol) {
        let content = braceContent.trimmingCharacters(in: .whitespaces)
        guard !content.isEmpty, !content.hasPrefix(">") else { return nil }

        if let colon = content.firstIndex(of: ":"), content[colon...].contains("|") {
            let name = content[..<colon].trimmingCharacters(in: .whitespaces)
            var seen = Set<String>()
            let options = content[content.index(after: colon)...]
                .split(separator: "|")
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty && seen.insert($0).inserted }
            if !name.isEmpty, !options.isEmpty {
                self.init(name: name, options: options)
                return
            }
        } else if let equals = content.firstIndex(of: "=") {
            let name = content[..<equals].trimmingCharacters(in: .whitespaces)
            let value = content[content.index(after: equals)...].trimmingCharacters(in: .whitespaces)
            if !name.isEmpty {
                self.init(name: name, defaultValue: value.isEmpty ? nil : value)
                return
            }
        }
        self.init(name: content)
    }

    init(name: String, defaultValue: String? = nil, options: [String] = []) {
        self.name = name
        self.defaultValue = defaultValue
        self.options = options
    }

    /// Whether the placeholder offers fixed options instead of free input.
    var isChoice: Bool { !options.isEmpty }

    /// What the placeholder becomes when nothing is entered: the default value or the first option.
    var fallbackValue: String? {
        defaultValue ?? options.first
    }

    /// Adds what a later occurrence of the same placeholder declares, if this one declares nothing.
    mutating func merge(_ other: PlaceholderDefinition) {
        if defaultValue == nil { defaultValue = other.defaultValue }
        if options.isEmpty { options = other.options }
    }

    /// The values a fill-in form starts with. A declared default wins over a remembered value, because it belongs to
    /// this prompt; a remembered value is used for a choice only if it is one of the options.
    static func initialValues(
        for definitions: [PlaceholderDefinition],
        remembered: [String: String]
    ) -> [String: String] {
        var values: [String: String] = [:]
        for definition in definitions {
            let remembered = remembered[definition.name]
            if let defaultValue = definition.defaultValue {
                values[definition.name] = defaultValue
            } else if definition.isChoice {
                values[definition.name] = remembered.flatMap { definition.options.contains($0) ? $0 : nil }
                    ?? definition.options.first
            } else if let remembered {
                values[definition.name] = remembered
            }
        }
        return values
    }
}
