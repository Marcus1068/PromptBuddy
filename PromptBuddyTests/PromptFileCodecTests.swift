//
//  PromptFileCodecTests.swift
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

@MainActor
struct PromptFileCodecTests {
    @Test func roundTripsAllFields() {
        let file = PromptFile(
            title: "Code Review",
            content: "---\nInhalt mit Trennlinie\n\nund Leerzeilen\n",
            format: .markdown,
            tags: ["Swift", "Review"],
            isFavorite: true
        )
        let encoded = PromptFileCodec.encode(file)
        var expected = file
        expected.hasFrontMatter = true
        #expect(PromptFileCodec.decode(encoded, fileName: "egal.md") == expected)
    }

    @Test func usesFileNameWithoutFrontMatter() {
        let file = PromptFileCodec.decode("Nur Text", fileName: "Mein Prompt.txt")
        #expect(file.title == "Mein Prompt")
        #expect(file.format == .plainText)
        #expect(file.content == "Nur Text")
        #expect(file.tags.isEmpty)
    }

    @Test func keepsLeadingRuleThatIsNoFrontMatter() {
        let text = "---\nKein: Header hier\n---\nText"
        let file = PromptFileCodec.decode(text, fileName: "a.md")
        #expect(file.content == text)
        #expect(file.title == "a")
    }

    @Test func parsesQuotedValuesAndWindowsLineEndings() {
        let text = "---\r\ntitle: \"Mit: Doppelpunkt\"\r\ntags: ['#KI', Texte]\r\n---\r\nHallo"
        let file = PromptFileCodec.decode(text, fileName: "x.md")
        #expect(file.title == "Mit: Doppelpunkt")
        #expect(file.tags == ["KI", "Texte"])
        #expect(file.content == "Hallo")
    }

    @Test func createsSafeFileNames() {
        let file = PromptFile(title: "a/b: c?", content: "", format: .markdown)
        #expect(PromptFileCodec.fileName(for: file) == "a-b- c-.md")
        let empty = PromptFile(title: "  ", content: "", format: .plainText)
        #expect(PromptFileCodec.fileName(for: empty) == "Prompt.txt")
    }

    @Test func makesFileNamesUnique() {
        let names = PromptFileCodec.uniqueFileNames(["A.md", "a.md", "A.md", "B.txt"])
        #expect(names == ["A.md", "a 2.md", "A 3.md", "B.txt"])
    }
}
