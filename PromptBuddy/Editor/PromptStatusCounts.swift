//
//  PromptStatusCounts.swift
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

import SwiftData
import SwiftUI

/// The word, character, estimated token and placeholder counts of the status bar, without a container,
/// so the status bar can lay them out in a row or a column.
struct PromptStatusCounts: View {
    let prompt: Prompt

    var body: some View {
        Text("\(wordCount) Wörter")
        Text("\(prompt.content.count) Zeichen")
        TokenEstimateText(text: prompt.content)
        if !prompt.placeholders.isEmpty {
            Label("\(prompt.placeholders.count) Platzhalter", systemImage: "curlybraces")
        }
    }

    private var wordCount: Int {
        prompt.content.split(whereSeparator: \.isWhitespace).count
    }
}
