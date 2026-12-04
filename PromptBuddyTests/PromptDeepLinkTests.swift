//
//  PromptDeepLinkTests.swift
//  PromptBuddyTests
//

import Foundation
@testable import PromptBuddy
import Testing

struct PromptDeepLinkTests {
    private let id = UUID()

    @Test func linksSurviveTheirURL() {
        #expect(PromptDeepLink(url: PromptDeepLink.open(id).url) == .open(id))
        #expect(PromptDeepLink(url: PromptDeepLink.fill(id).url) == .fill(id))
        #expect(PromptDeepLink.fill(id).url.absoluteString == "promptbuddy://fill/\(id.uuidString)")
    }

    @Test func otherURLsAreIgnored() throws {
        let urls = [
            "https://fill/\(id.uuidString)",
            "promptbuddy://share/\(id.uuidString)",
            "promptbuddy://fill/keine-id"
        ]
        for string in urls {
            #expect(PromptDeepLink(url: try #require(URL(string: string))) == nil)
        }
    }
}
