//
//  TokenEstimator.swift
//  PromptBuddy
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

/// Estimates how many tokens an AI model counts in a text. Every model splits text differently, so this is a rough
/// guide for long prompts, not an exact count.
///
/// Ordinary English text has about four characters per token. German has longer words that split into more pieces,
/// so the estimate is never below 1.3 tokens per word. Punctuation, brackets and other symbols, frequent in code
/// and Markdown, often become tokens of their own and count a little extra.
nonisolated enum TokenEstimator {
    static func estimate(_ text: String) -> Int {
        guard !text.isEmpty else { return 0 }
        let characters = Double(text.count)
        let words = Double(text.split(whereSeparator: \.isWhitespace).count)
        let symbols = Double(text.unicodeScalars.count { scalar in
            CharacterSet.punctuationCharacters.contains(scalar) || CharacterSet.symbols.contains(scalar)
        })
        let estimate = max(characters / 4, words * 1.3) + symbols * 0.25
        return max(1, Int(estimate.rounded()))
    }
}
