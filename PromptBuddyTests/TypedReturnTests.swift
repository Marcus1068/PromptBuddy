//
//  TypedReturnTests.swift
//  PromptBuddyTests
//

@testable import PromptBuddy
import Testing

struct TypedReturnTests {
    @Test func returnAtTheEndIsRemoved() {
        #expect(TypedReturn.removing(from: "kurz\n", previous: "kurz") == "kurz")
    }

    @Test func returnInTheMiddleIsRemoved() {
        #expect(TypedReturn.removing(from: "ku\nrz", previous: "kurz") == "kurz")
    }

    @Test func returnInAnEmptyFieldIsRemoved() {
        #expect(TypedReturn.removing(from: "\n", previous: "") == "")
    }

    @Test func otherEditsAreKept() {
        #expect(TypedReturn.removing(from: "kurz!", previous: "kurz") == nil)
        #expect(TypedReturn.removing(from: "kur", previous: "kurz") == nil)
        #expect(TypedReturn.removing(from: "kurz", previous: "kurz") == nil)
    }

    @Test func pastedLineBreaksAreKept() {
        #expect(TypedReturn.removing(from: "Hallo\nWelt", previous: "") == nil)
        #expect(TypedReturn.removing(from: "a\nb\n", previous: "a\nb") == "a\nb")
        #expect(TypedReturn.removing(from: "Zeile 1\nZeile 2", previous: "Zeile 1") == nil)
    }

    @Test func returnMovesToTheNextPlaceholder() {
        let names = ["Tonfall", "E-Mail"]
        #expect(PlaceholderFocus.name(after: "Tonfall", in: names) == "E-Mail")
        #expect(PlaceholderFocus.name(after: "E-Mail", in: names) == nil)
        #expect(PlaceholderFocus.name(after: "Unbekannt", in: names) == nil)
    }
}
