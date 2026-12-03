//
//  PlaceholderParserTests.swift
//  PromptBuddyTests
//

@testable import PromptBuddy
import Testing

@MainActor
struct PlaceholderParserTests {
    @Test func findsDistinctPlaceholdersInOrder() {
        let text = "Schreibe über {{Thema}} für {{ Zielgruppe }}. Nochmal {{Thema}}."
        #expect(PlaceholderParser.placeholders(in: text) == ["Thema", "Zielgruppe"])
    }

    @Test func ignoresEmptyAndMultilineBraces() {
        #expect(PlaceholderParser.placeholders(in: "{{}} und {{\n}} und {single}").isEmpty)
    }

    @Test func fillsKnownValuesAndKeepsMissingOnes() {
        let text = "Hallo {{Name}}, willkommen bei {{ Firma }} in {{Stadt}}."
        let filled = PlaceholderParser.fill(text, with: ["Name": "Marcus", "Firma": "Acme", "Stadt": ""])
        #expect(filled == "Hallo Marcus, willkommen bei Acme in {{Stadt}}.")
    }

    @Test func supportsSpacesAndUmlautsInNames() {
        let text = "{{Länge des Textes}}"
        #expect(PlaceholderParser.placeholders(in: text) == ["Länge des Textes"])
        #expect(PlaceholderParser.fill(text, with: ["Länge des Textes": "kurz"]) == "kurz")
    }
}
