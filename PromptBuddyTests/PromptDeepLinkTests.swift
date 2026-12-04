//
//  PromptDeepLinkTests.swift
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
