//
//  MarkdownPlainTextTests.swift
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

struct MarkdownPlainTextTests {
    @Test func blockMarksAreRemoved() {
        let markdown = "# Code-Review\n> Hinweis\n- Fehler\n* Stil\n- [ ] Offen\n1. Erstens"
        #expect(MarkdownPlainText.preview(of: markdown) == "Code-Review\nHinweis\nFehler\nStil\nOffen\n1. Erstens")
    }

    @Test func inlineFormattingIsRemoved() {
        #expect(MarkdownPlainText.preview(of: "Ein **fetter** und *kursiver* Text mit `Code`") ==
            "Ein fetter und kursiver Text mit Code")
        #expect(MarkdownPlainText.preview(of: "Siehe [die Doku](https://example.com)") == "Siehe die Doku")
    }

    @Test func placeholdersStay() {
        #expect(MarkdownPlainText.preview(of: "Du bist ein **{{Sprache}}**-Entwickler") ==
            "Du bist ein {{Sprache}}-Entwickler")
        #expect(MarkdownPlainText.preview(of: "Die ISO liegt unter <path> und {{file_name}}") ==
            "Die ISO liegt unter <path> und {{file_name}}")
    }

    @Test func codeBlocksKeepTheirText() {
        #expect(MarkdownPlainText.preview(of: "Code:\n```swift\nlet a = **b**\n```\nEnde") ==
            "Code:\nlet a = **b**\nEnde")
    }

    @Test func plainWordsWithUnderscoresStay() {
        #expect(MarkdownPlainText.preview(of: "Die Datei file_name_v2 lesen") == "Die Datei file_name_v2 lesen")
    }

    @Test func longTextsStopAfterTheLimit() {
        let markdown = Array(repeating: "Zeile mit etwas Text", count: 100).joined(separator: "\n")
        #expect(MarkdownPlainText.preview(of: markdown, limit: 50).count < 100)
    }
}
