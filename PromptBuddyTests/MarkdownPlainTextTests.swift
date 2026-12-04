//
//  MarkdownPlainTextTests.swift
//  PromptBuddyTests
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
