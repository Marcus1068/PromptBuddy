//
//  MarkdownTokenizerTests.swift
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
struct MarkdownTokenizerTests {
    /// The text covered by each token of a kind.
    private func texts(of kind: MarkdownToken.Kind, in text: String, format: PromptFormat = .markdown) -> [String] {
        MarkdownTokenizer.tokens(in: text, format: format)
            .filter { $0.kind == kind }
            .map { String(text[$0.range]) }
    }

    @Test func detectsHeadings() {
        let text = "# Titel\nText\n### Unterpunkt\n#KeinHeading"
        #expect(texts(of: .heading, in: text) == ["# Titel", "### Unterpunkt"])
    }

    @Test func detectsBoldAndItalicWithoutOverlap() {
        let text = "Das ist **fett** und *kursiv* und __auch fett__."
        #expect(texts(of: .bold, in: text) == ["**fett**", "__auch fett__"])
        #expect(texts(of: .italic, in: text) == ["*kursiv*"])
    }

    @Test func doesNotTreatSnakeCaseAsItalic() {
        #expect(texts(of: .italic, in: "Nutze my_variable_name hier").isEmpty)
    }

    @Test func detectsInlineCodeAndSkipsFormattingInside() {
        let text = "Rufe `**nicht fett**` auf"
        #expect(texts(of: .inlineCode, in: text) == ["`**nicht fett**`"])
        #expect(texts(of: .bold, in: text).isEmpty)
    }

    @Test func detectsCodeBlocks() {
        let text = "Vorher\n```swift\nlet x = 1\n# kein Heading\n```\nNachher"
        #expect(texts(of: .codeFence, in: text) == ["```swift", "```"])
        #expect(texts(of: .codeBlock, in: text) == ["let x = 1", "# kein Heading"])
        #expect(texts(of: .heading, in: text).isEmpty)
    }

    @Test func detectsListMarkersQuotesLinksAndRules() {
        let text = "- Punkt\n1. Erster\n> Zitat\n[Apple](https://apple.com)\n---"
        #expect(texts(of: .listMarker, in: text) == ["- ", "1. "])
        #expect(texts(of: .blockquote, in: text) == ["> Zitat"])
        #expect(texts(of: .link, in: text) == ["[Apple](https://apple.com)"])
        #expect(texts(of: .horizontalRule, in: text) == ["---"])
    }

    @Test func plainTextOnlyHighlightsPlaceholders() {
        let text = "# Kein Heading mit {{Wert}}"
        let tokens = MarkdownTokenizer.tokens(in: text, format: .plainText)
        #expect(tokens.map(\.kind) == [.placeholder])
        #expect(texts(of: .placeholder, in: text, format: .plainText) == ["{{Wert}}"])
    }

    @Test func handlesEmptyAndUnusualInput() {
        #expect(MarkdownTokenizer.tokens(in: "", format: .markdown).isEmpty)
        #expect(texts(of: .bold, in: "**nicht geschlossen").isEmpty)
        #expect(texts(of: .heading, in: "#").count == 1)
    }

    @Test func suggestsFormatForPastedText() {
        #expect(PromptTitleSuggester.format(for: "# Titel\n- Punkt") == .markdown)
        #expect(PromptTitleSuggester.format(for: "Einfach nur ein Satz.") == .plainText)
    }

    @Test func suggestsTitleFromFirstLine() {
        #expect(PromptTitleSuggester.title(for: "\n\n## Code Review\nText") == "Code Review")
        #expect(PromptTitleSuggester.title(for: "   ") == nil)
        let long = String(repeating: "a", count: 100)
        #expect(PromptTitleSuggester.title(for: long)?.count == PromptTitleSuggester.maximumLength)
    }
}
