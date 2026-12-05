//
//  PlaceholderParser.swift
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

/// Finds and fills placeholders in prompt text: `{{Name}}` and, optionally, `<Name>`.
///
/// Braces may also declare a default value, `{{Name=Wert}}`, or options, `{{Name:a|b|c}}`; see
/// ``PlaceholderDefinition``. `{{>Titel}}` is a snippet, not a placeholder.
///
/// Prompts often contain angle brackets that are *not* placeholders, so `<Name>` only counts when
/// - the name starts with a letter or digit and contains only letters, digits, spaces, `-`, `_` and `.` (at most
///   40 characters, not ending in `.`), so file names like `<datei.zip>` and versions like `<0.12.0>` count,
///   while tags with attributes, self-closing tags, URLs, mail addresses and arrows don't,
/// - there is no closing tag `</Name>` anywhere in the text, so XML sections like `<instructions>…</instructions>`
///   stay untouched,
/// - the name isn't a common HTML tag such as `<br>` or `<details>`,
/// - the `<` doesn't directly follow a letter or digit, which rules out generics like `Array<String>`,
/// - it isn't inside Markdown code (`` `…` `` or a fenced code block).
nonisolated enum PlaceholderParser {
    /// Matches `{{ name }}`. Capture 1 is the name, possibly with surrounding whitespace.
    static var pattern: Regex<(Substring, Substring)> {
        #/\{\{\s*([^{}\n]+?)\s*\}\}/#
    }

    /// Matches `<name>` candidates. Capture 1 is the name; the rules above are checked separately.
    static var angleBracketPattern: Regex<(Substring, Substring)> {
        #/<([^<>\n]{1,40})>/#
    }

    /// HTML tags that are commonly written into Markdown and must never become placeholders.
    static let htmlTags: Set<String> = [
        "a", "abbr", "b", "blockquote", "body", "br", "center", "code", "dd", "del", "details", "div", "dl", "dt",
        "em", "figure", "font", "h1", "h2", "h3", "h4", "h5", "h6", "head", "hr", "html", "i", "img", "ins", "kbd",
        "li", "mark", "ol", "p", "pre", "q", "s", "samp", "small", "span", "strong", "sub", "summary", "sup",
        "table", "tbody", "td", "th", "thead", "tr", "tt", "u", "ul", "var", "wbr"
    ]

    // MARK: - Finding

    /// Every placeholder occurrence, in text order.
    static func matches(
        in text: String,
        recognizesAngleBrackets: Bool = PlaceholderSettings.recognizesAngleBrackets
    ) -> [PlaceholderMatch] {
        let braceMatches = text.matches(of: pattern).compactMap { match -> PlaceholderMatch? in
            guard let definition = PlaceholderDefinition(braceContent: match.output.1) else { return nil }
            return PlaceholderMatch(
                range: match.range,
                name: definition.name,
                syntax: .braces,
                defaultValue: definition.defaultValue,
                options: definition.options
            )
        }
        guard recognizesAngleBrackets else { return braceMatches }

        let closingTags = closingTagNames(in: text)
        let codeRanges = codeRanges(in: text)
        let angleMatches = text.matches(of: angleBracketPattern).compactMap { match -> PlaceholderMatch? in
            let name = String(match.output.1)
            guard isAngleBracketName(name),
                  !closingTags.contains(name.lowercased()),
                  !htmlTags.contains(name.lowercased()),
                  !followsWordCharacter(match.range.lowerBound, in: text),
                  !codeRanges.contains(where: { $0.overlaps(match.range) }),
                  !braceMatches.contains(where: { $0.range.overlaps(match.range) }) else { return nil }
            return PlaceholderMatch(range: match.range, name: name, syntax: .angleBrackets)
        }

        return (braceMatches + angleMatches).sorted { $0.range.lowerBound < $1.range.lowerBound }
    }

    /// The distinct placeholder names in the text, in order of first appearance.
    /// `{{path}}` and `<path>` are the same placeholder.
    static func placeholders(
        in text: String,
        recognizesAngleBrackets: Bool = PlaceholderSettings.recognizesAngleBrackets
    ) -> [String] {
        var seen = Set<String>()
        return matches(in: text, recognizesAngleBrackets: recognizesAngleBrackets)
            .map(\.name)
            .filter { seen.insert($0).inserted }
    }

    /// The distinct placeholders with their default values and options, in order of first appearance. When a name
    /// appears more than once, the first declared default value and options count for all occurrences.
    static func definitions(
        in text: String,
        recognizesAngleBrackets: Bool = PlaceholderSettings.recognizesAngleBrackets
    ) -> [PlaceholderDefinition] {
        var definitions: [PlaceholderDefinition] = []
        var indices: [String: Int] = [:]
        for match in matches(in: text, recognizesAngleBrackets: recognizesAngleBrackets) {
            if let index = indices[match.name] {
                definitions[index].merge(match.definition)
            } else {
                indices[match.name] = definitions.count
                definitions.append(match.definition)
            }
        }
        return definitions
    }

    // MARK: - Filling

    /// Replaces each placeholder with its value. Without a value, the default value or first option is used;
    /// placeholders without any of these are left as they are.
    static func fill(
        _ text: String,
        with values: [String: String],
        recognizesAngleBrackets: Bool = PlaceholderSettings.recognizesAngleBrackets
    ) -> String {
        let fallbacks = fallbackValues(in: text, recognizesAngleBrackets: recognizesAngleBrackets)
        return segments(of: text, recognizesAngleBrackets: recognizesAngleBrackets).map { segment in
            switch segment {
            case .text(let string):
                string
            case .placeholder(let name, let original):
                values[name].flatMap { $0.isEmpty ? nil : $0 } ?? fallbacks[name] ?? original
            }
        }
        .joined()
    }

    /// The default value or first option of each placeholder that has one.
    static func fallbackValues(
        in text: String,
        recognizesAngleBrackets: Bool = PlaceholderSettings.recognizesAngleBrackets
    ) -> [String: String] {
        var fallbacks: [String: String] = [:]
        for definition in definitions(in: text, recognizesAngleBrackets: recognizesAngleBrackets) {
            fallbacks[definition.name] = definition.fallbackValue
        }
        return fallbacks
    }

    /// The text split into plain parts and placeholders.
    static func segments(
        of text: String,
        recognizesAngleBrackets: Bool = PlaceholderSettings.recognizesAngleBrackets
    ) -> [PlaceholderSegment] {
        var segments: [PlaceholderSegment] = []
        var position = text.startIndex
        for match in matches(in: text, recognizesAngleBrackets: recognizesAngleBrackets) {
            if position < match.range.lowerBound {
                segments.append(.text(String(text[position..<match.range.lowerBound])))
            }
            segments.append(.placeholder(name: match.name, original: String(text[match.range])))
            position = match.range.upperBound
        }
        if position < text.endIndex {
            segments.append(.text(String(text[position...])))
        }
        return segments
    }

    // MARK: - Rules for <Name>

    /// Letters, digits, spaces, `-`, `_` and `.`; starts with a letter or digit, has no whitespace at either end
    /// and doesn't end in `.`, so a file name such as `datei.zip` or a version such as `0.12.0` counts.
    static func isAngleBracketName(_ name: String) -> Bool {
        guard let first = name.first, first.isLetter || first.isNumber,
              let last = name.last, !last.isWhitespace, last != "." else { return false }
        return name.allSatisfy { $0.isLetter || $0.isNumber || " -_.".contains($0) }
    }

    /// Lowercased names of all `</name>` closing tags in the text.
    private static func closingTagNames(in text: String) -> Set<String> {
        Set(text.matches(of: #/<\/\s*([^<>\s/]+)\s*>/#).map { $0.output.1.lowercased() })
    }

    /// Whether the character before `index` is a letter or digit, as in `Array<String>`.
    private static func followsWordCharacter(_ index: String.Index, in text: String) -> Bool {
        guard index > text.startIndex else { return false }
        let previous = text[text.index(before: index)]
        return previous.isLetter || previous.isNumber
    }

    /// Ranges of fenced code blocks and inline code spans, where angle brackets are literal.
    static func codeRanges(in text: String) -> [Range<String.Index>] {
        var ranges: [Range<String.Index>] = []
        var fenceStart: String.Index?

        for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
            let trimmed = line.drop { $0 == " " || $0 == "\t" }
            if trimmed.hasPrefix("```") || trimmed.hasPrefix("~~~") {
                if let start = fenceStart {
                    ranges.append(start..<line.endIndex)
                    fenceStart = nil
                } else {
                    fenceStart = line.startIndex
                }
                continue
            }
            guard fenceStart == nil else { continue }
            ranges += line.matches(of: #/`[^`]+`/#).map(\.range)
        }
        if let start = fenceStart {
            ranges.append(start..<text.endIndex)
        }
        return ranges
    }
}
