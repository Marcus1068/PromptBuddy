//
//  MenuBarPromptRow.swift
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

/// A prompt in the menu bar list. Shows a checkmark right after copying.
/// Matches of the search are marked like with a highlighter pen.
struct MenuBarPromptRow: View {
    let prompt: Prompt
    let isCopied: Bool
    var searchText = ""

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(SearchHighlighter.highlighted(prompt.displayTitle, query: searchText))
                    .lineLimit(1)
                Text(SearchHighlighter.highlighted(prompt.previewText(around: searchText), query: searchText))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            if isCopied {
                Label("Kopiert", systemImage: "checkmark.circle.fill")
                    .labelStyle(.iconOnly)
                    .foregroundStyle(.green)
            } else if !prompt.placeholders.isEmpty {
                Label("Hat Platzhalter", systemImage: "curlybraces")
                    .labelStyle(.iconOnly)
                    .foregroundStyle(.secondary)
            } else if prompt.isFavorite {
                Label("Favorit", systemImage: "star.fill")
                    .labelStyle(.iconOnly)
                    .foregroundStyle(.yellow)
            }
        }
        .contentShape(.rect)
    }
}
