//
//  TokenEstimatorTests.swift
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

struct TokenEstimatorTests {
    @Test func emptyTextHasNoTokens() {
        #expect(TokenEstimator.estimate("") == 0)
    }

    @Test func anyTextHasAtLeastOneToken() {
        #expect(TokenEstimator.estimate("a") == 1)
        #expect(TokenEstimator.estimate(" ") == 1)
    }

    @Test func englishTextHasAboutFourCharactersPerToken() {
        // 52 characters, which tokenizers usually split into 11 to 13 tokens.
        let estimate = TokenEstimator.estimate("Summarize the following article in three sentences.")
        #expect((11...15).contains(estimate))
    }

    @Test func shortWordsCountAtLeastOneTokenEach() {
        // 20 two-letter words are 59 characters, but at least 20 tokens.
        let text = Array(repeating: "an", count: 20).joined(separator: " ")
        #expect(TokenEstimator.estimate(text) >= 20)
    }

    @Test func codeCountsMoreThanProseOfTheSameLength() {
        let prose = "This sentence is ordinary prose with no symbols at all."
        let code = "if (a[i] != b[i]) { return x->y; } // done: ok? [x]"
        #expect(code.count <= prose.count)
        #expect(TokenEstimator.estimate(code) > TokenEstimator.estimate(prose))
    }

    @Test func longerTextHasMoreTokens() {
        let sentence = "Prüfe den folgenden Text auf Rechtschreibung und Grammatik. "
        #expect(TokenEstimator.estimate(sentence + sentence) > TokenEstimator.estimate(sentence))
    }
}
