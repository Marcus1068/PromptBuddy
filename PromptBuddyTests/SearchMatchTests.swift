//
//  SearchMatchTests.swift
//  PromptBuddyTests
//

@testable import PromptBuddy
import Testing

struct SearchMatchTests {
    private func matches(of query: String, in text: String) -> [String] {
        SearchMatch.ranges(of: query, in: text).map { String(text[$0]) }
    }

    @Test func findsEveryOccurrence() {
        #expect(matches(of: "code", in: "Code-Review: prüfe den Code") == ["Code", "Code"])
    }

    @Test func ignoresCaseAndAccents() {
        #expect(matches(of: "uber", in: "Über PromptBuddy") == ["Über"])
        #expect(matches(of: "ÄNDERE", in: "ändere nichts") == ["ändere"])
    }

    @Test func emptyQueryFindsNothing() {
        #expect(matches(of: "", in: "Text").isEmpty)
        #expect(matches(of: "  ", in: "Text mit Leerzeichen").isEmpty)
        #expect(matches(of: "fehlt", in: "Text").isEmpty)
    }

    @Test func surroundingSpacesAreIgnored() {
        #expect(matches(of: " Mail ", in: "E-Mail umformulieren") == ["Mail"])
    }

    @Test func excerptStartsNearAFarMatch() {
        let text = "Lies den Artikel unter dem Link und fasse ihn in wenigen Stichpunkten zusammen."
        #expect(SearchMatch.excerpt(of: text, around: "Stichpunkten") ==
            "…Link und fasse ihn in wenigen Stichpunkten zusammen.")
        #expect(SearchMatch.excerpt(of: text, around: "zusammen") ==
            "…ihn in wenigen Stichpunkten zusammen.")
    }

    @Test func excerptKeepsTextWithAnEarlyOrNoMatch() {
        let text = "Lies den Artikel unter dem Link"
        #expect(SearchMatch.excerpt(of: text, around: "Artikel") == text)
        #expect(SearchMatch.excerpt(of: text, around: "fehlt") == text)
    }
}
