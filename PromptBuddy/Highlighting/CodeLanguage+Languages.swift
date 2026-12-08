//
//  CodeLanguage+Languages.swift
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

/// The languages PromptBuddy highlights.
nonisolated extension CodeLanguage {
    private static let cStyleComment = Delimiters(open: "/*", close: "*/")

    static let swift = CodeLanguage(
        keywords: [
            "actor", "any", "as", "associatedtype", "async", "await", "borrowing", "break", "case", "catch", "class",
            "consuming", "continue", "default", "defer", "deinit", "didSet", "do", "else", "enum", "extension",
            "fallthrough", "fileprivate", "final", "for", "func", "get", "guard", "if", "import", "in", "indirect",
            "init", "inout", "internal", "is", "isolated", "lazy", "let", "macro", "mutating", "nonisolated",
            "nonmutating", "open", "operator", "override", "private", "protocol", "public", "repeat", "rethrows",
            "return", "sending", "set", "some", "static", "struct", "subscript", "super", "switch", "throw",
            "throws", "try", "typealias", "unowned", "var", "weak", "where", "while", "willSet"
        ],
        literals: ["true", "false", "nil", "self", "Self"],
        lineComments: ["//"],
        blockComment: cStyleComment,
        stringDelimiters: ["\"\"\"", "\""],
        attributePrefixes: [UInt8(ascii: "@"), UInt8(ascii: "#")],
        highlightsTypes: true
    )

    static let python = CodeLanguage(
        keywords: [
            "and", "as", "assert", "async", "await", "break", "case", "class", "continue", "def", "del", "elif",
            "else", "except", "finally", "for", "from", "global", "if", "import", "in", "is", "lambda", "match",
            "nonlocal", "not", "or", "pass", "raise", "return", "try", "while", "with", "yield"
        ],
        literals: ["True", "False", "None", "self", "cls"],
        lineComments: ["#"],
        stringDelimiters: ["\"\"\"", "'''", "\"", "'"],
        attributePrefixes: [UInt8(ascii: "@")],
        highlightsTypes: true
    )

    private static let javaScriptKeywords: Set<String> = [
        "async", "await", "break", "case", "catch", "class", "const", "continue", "debugger", "default", "delete",
        "do", "else", "export", "extends", "finally", "for", "from", "function", "get", "if", "import", "in",
        "instanceof", "let", "new", "of", "return", "set", "static", "super", "switch", "throw", "try", "typeof",
        "var", "void", "while", "with", "yield"
    ]

    static let javaScript = CodeLanguage(
        keywords: javaScriptKeywords,
        literals: ["true", "false", "null", "undefined", "NaN", "Infinity", "this"],
        lineComments: ["//"],
        blockComment: cStyleComment,
        stringDelimiters: ["`", "\"", "'"],
        attributePrefixes: [UInt8(ascii: "@")],
        highlightsTypes: true
    )

    static let typeScript = CodeLanguage(
        keywords: javaScriptKeywords.union([
            "abstract", "any", "as", "asserts", "boolean", "declare", "enum", "implements", "infer", "interface",
            "is", "keyof", "module", "namespace", "never", "number", "object", "private", "protected", "public",
            "readonly", "satisfies", "string", "symbol", "type", "unique", "unknown"
        ]),
        literals: javaScript.literals,
        lineComments: ["//"],
        blockComment: cStyleComment,
        stringDelimiters: ["`", "\"", "'"],
        attributePrefixes: [UInt8(ascii: "@")],
        highlightsTypes: true
    )

    /// JSON, with the comments of JSONC so configuration files read well too.
    static let json = CodeLanguage(
        literals: ["true", "false", "null"],
        lineComments: ["//"],
        blockComment: cStyleComment,
        stringDelimiters: ["\""],
        highlightsKeys: true
    )

    static let yaml = CodeLanguage(
        literals: ["true", "false", "True", "False", "yes", "no", "on", "off", "null", "Null", "~"],
        lineComments: ["#"],
        lineCommentNeedsSpaceBefore: true,
        highlightsKeys: true,
        allowsHyphenInNames: true
    )

    static let shell = CodeLanguage(
        keywords: [
            "alias", "break", "case", "continue", "declare", "do", "done", "elif", "else", "esac", "exit", "export",
            "fi", "for", "function", "if", "in", "local", "readonly", "return", "select", "shift", "source", "then",
            "time", "unset", "until", "while"
        ],
        literals: ["true", "false"],
        lineComments: ["#"],
        lineCommentNeedsSpaceBefore: true,
        stringDelimiters: ["\"", "'", "`"],
        highlightsVariables: true
    )

    static let html = CodeLanguage(
        blockComment: Delimiters(open: "<!--", close: "-->"),
        isCaseInsensitive: true,
        allowsHyphenInNames: true,
        isMarkup: true
    )

    static let css = CodeLanguage(
        literals: ["important", "inherit", "initial", "unset", "none", "auto"],
        blockComment: cStyleComment,
        attributePrefixes: [UInt8(ascii: "@")],
        highlightsKeys: true,
        allowsHyphenInNames: true,
        hashNamesAreLiterals: true
    )

    static let sql = CodeLanguage(
        keywords: [
            "add", "all", "alter", "and", "as", "asc", "avg", "begin", "between", "by", "case", "check", "column",
            "commit", "constraint", "count", "create", "cross", "default", "delete", "desc", "distinct", "drop",
            "else", "end", "exists", "foreign", "from", "full", "group", "having", "if", "in", "index", "inner",
            "insert", "into", "is", "join", "key", "left", "like", "limit", "max", "min", "not", "offset", "on",
            "or", "order", "outer", "primary", "recursive", "references", "returning", "right", "rollback",
            "select", "set", "sum", "table", "then", "transaction", "union", "unique", "update", "values", "view",
            "when", "where", "with"
        ],
        literals: ["true", "false", "null"],
        lineComments: ["--"],
        blockComment: cStyleComment,
        isCaseInsensitive: true
    )
}
