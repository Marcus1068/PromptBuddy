//
//  CodeLanguage.swift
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

/// The rules `CodeTokenizer` needs to color one programming language. Deliberately simple: it finds keywords,
/// strings, comments and numbers, not the grammar.
nonisolated struct CodeLanguage: Equatable, Sendable {
    /// Opening and closing marks of a block comment, such as `/*` and `*/`.
    struct Delimiters: Equatable, Sendable {
        var open: String
        var close: String
    }

    var keywords: Set<String> = []
    /// Constants such as `true` and `null`.
    var literals: Set<String> = []
    var lineComments: [String] = []
    var blockComment: Delimiters?
    /// A line comment only starts at the beginning of a line or after whitespace, as `#` in shell scripts and YAML.
    var lineCommentNeedsSpaceBefore = false
    /// String quotes, the longest first. Triple quotes and backticks may span lines.
    var stringDelimiters: [String] = ["\"", "'"]
    /// Characters that mark an attribute when a name follows directly, such as `@` and `#`.
    var attributePrefixes: Set<UInt8> = []
    /// Whether keywords are matched regardless of case, as in SQL and HTML.
    var isCaseInsensitive = false
    /// Whether a name that starts with a capital letter is colored as a type.
    var highlightsTypes = false
    /// Whether a name or string directly before `:` is a key, as in JSON, YAML and CSS.
    var highlightsKeys = false
    /// Whether names may contain `-`, as CSS properties and YAML keys do.
    var allowsHyphenInNames = false
    /// Whether `$NAME` and `${…}` are variables.
    var highlightsVariables = false
    /// Whether `#fff` and `#main` are literals, as in CSS.
    var hashNamesAreLiterals = false
    /// Whether the text is markup: only tags, their attributes and comments are colored.
    var isMarkup = false
}
