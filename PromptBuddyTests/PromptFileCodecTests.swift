//
//  PromptFileCodecTests.swift
//  PromptBuddyTests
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
        #expect(PromptFileCodec.decode(encoded, fileName: "egal.md") == file)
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
