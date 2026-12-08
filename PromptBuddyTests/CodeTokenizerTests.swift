//
//  CodeTokenizerTests.swift
//  PromptBuddyTests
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

@testable import PromptBuddy
import Testing

struct CodeTokenizerTests {
    /// The texts of all tokens of `kind` in `text`.
    private func texts(_ kind: CodeToken.Kind, in text: String, _ language: CodeLanguage) -> [String] {
        CodeTokenizer.tokens(in: text, language: language)
            .filter { $0.kind == kind }
            .map { String(text[$0.range]) }
    }

    @Test func findsSwiftKeywordsTypesStringsAndComments() {
        let code = """
        @MainActor
        final class Greeter: Sendable {
            let name = "Welt" // Kommentar
            /* Block */ var count = 42
        }
        """
        #expect(texts(.attribute, in: code, .swift) == ["@MainActor"])
        #expect(texts(.keyword, in: code, .swift) == ["final", "class", "let", "var"])
        #expect(texts(.type, in: code, .swift) == ["Greeter", "Sendable"])
        #expect(texts(.string, in: code, .swift) == ["\"Welt\""])
        #expect(texts(.comment, in: code, .swift) == ["// Kommentar", "/* Block */"])
        #expect(texts(.number, in: code, .swift) == ["42"])
    }

    @Test func keywordsInsideStringsAndCommentsStayUncolored() {
        let code = "let text = \"if let\" // return"
        #expect(texts(.keyword, in: code, .swift) == ["let"])
    }

    @Test func multilineStringsSpanLines() {
        let code = "x = \"\"\"\nEins\nZwei\n\"\"\"\ny = 1"
        #expect(texts(.string, in: code, .python) == ["\"\"\"\nEins\nZwei\n\"\"\""])
        #expect(texts(.number, in: code, .python) == ["1"])
    }

    @Test func unclosedStringEndsAtLineBreak() {
        let code = "let a = \"offen\nlet b = 2"
        #expect(texts(.string, in: code, .swift) == ["\"offen"])
        #expect(texts(.keyword, in: code, .swift) == ["let", "let"])
    }

    @Test func escapedQuotesDontEndStrings() {
        let code = #"print("Sag \"Hallo\"")"#
        #expect(texts(.string, in: code, .python) == [#""Sag \"Hallo\"""#])
    }

    @Test func pythonDecoratorsAndLiterals() {
        let code = "@dataclass\ndef run(self):\n    return None  # fertig"
        #expect(texts(.attribute, in: code, .python) == ["@dataclass"])
        #expect(texts(.keyword, in: code, .python) == ["def", "return"])
        #expect(texts(.literal, in: code, .python) == ["self", "None"])
        #expect(texts(.comment, in: code, .python) == ["# fertig"])
    }

    @Test func jsonKeysDifferFromValues() {
        let code = #"{"name": "PromptBuddy", "stars": 5, "open": true}"#
        #expect(texts(.property, in: code, .json) == [#""name""#, #""stars""#, #""open""#])
        #expect(texts(.string, in: code, .json) == [#""PromptBuddy""#])
        #expect(texts(.number, in: code, .json) == ["5"])
        #expect(texts(.literal, in: code, .json) == ["true"])
    }

    @Test func yamlKeysWithHyphensAndComments() {
        let code = "runs-on: macos-latest # Runner\nurl: http://a#b"
        #expect(texts(.property, in: code, .yaml) == ["runs-on", "url"])
        #expect(texts(.comment, in: code, .yaml) == ["# Runner"])
    }

    @Test func shellVariablesAndCommentsNeedSpaceBefore() {
        let code = "echo $HOME ${USER} $# # Ende"
        #expect(texts(.variable, in: code, .shell) == ["$HOME", "${USER}", "$#"])
        #expect(texts(.comment, in: code, .shell) == ["# Ende"])
    }

    @Test func htmlTagsAttributesAndComments() {
        let code = #"<!-- Kopf --><a href="x.html">if</a>"#
        #expect(texts(.comment, in: code, .html) == ["<!-- Kopf -->"])
        #expect(texts(.tag, in: code, .html) == ["<a", ">", "</a", ">"])
        #expect(texts(.property, in: code, .html) == ["href"])
        #expect(texts(.string, in: code, .html) == [#""x.html""#])
        #expect(texts(.keyword, in: code, .html).isEmpty)
    }

    @Test func cssPropertiesColorsAndAtRules() {
        let code = "@media print { a:hover { font-size: 12px; color: #fff; } }"
        #expect(texts(.attribute, in: code, .css) == ["@media"])
        #expect(texts(.property, in: code, .css) == ["font-size", "color"])
        #expect(texts(.number, in: code, .css) == ["12px"])
        #expect(texts(.literal, in: code, .css) == ["#fff"])
    }

    @Test func sqlKeywordsIgnoreCase() {
        let code = "SELECT name FROM users WHERE id = 1 -- alle"
        #expect(texts(.keyword, in: code, .sql) == ["SELECT", "FROM", "WHERE"])
        #expect(texts(.comment, in: code, .sql) == ["-- alle"])
    }

    @Test func commentsEndAtEveryKindOfLineBreak() {
        let code = "// eins\u{2028}let a = 1\r\n// zwei\rvar b"
        #expect(texts(.comment, in: code, .swift) == ["// eins", "// zwei"])
        #expect(texts(.keyword, in: code, .swift) == ["let", "var"])
    }

    @Test func handlesNonASCIIAndEmptyText() {
        #expect(CodeTokenizer.tokens(in: "", language: .swift).isEmpty)
        let code = "let größe = \"Ä😀\""
        #expect(texts(.string, in: code, .swift) == ["\"Ä😀\""])
        #expect(texts(.keyword, in: code, .swift) == ["let"])
    }
}
