//
//  PromptRowView.swift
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

/// A prompt in the list: title, preview, tags and date. Matches of the search are marked.
struct PromptRowView: View {
    let prompt: Prompt
    /// The current search text, whose matches get a yellow background.
    var searchText = ""

    var body: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .firstTextBaseline) {
                Text(SearchHighlighter.highlighted(prompt.displayTitle, query: searchText))
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
                if prompt.isFavorite {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                        .imageScale(.small)
                        .accessibilityLabel("Favorit")
                }
            }

            let preview = prompt.previewText(around: searchText)
            if !preview.isEmpty {
                Text(SearchHighlighter.highlighted(preview, query: searchText))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            HStack(alignment: .firstTextBaseline) {
                ForEach(prompt.sortedTags.prefix(3)) { tag in
                    Text(SearchHighlighter.highlighted("#" + tag.name, query: searchText))
                        .foregroundStyle(tag.color.color)
                        .lineLimit(1)
                }
                if prompt.sortedTags.count > 3 {
                    Text("+\(prompt.sortedTags.count - 3)")
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(prompt.updatedAt, format: .relative(presentation: .named))
                    .foregroundStyle(.tertiary)
            }
            .font(.caption)
        }
    }
}

#Preview {
    let container = PreviewSampleData.makeContainer()
    let prompts = (try? container.mainContext.fetch(FetchDescriptor<Prompt>())) ?? []
    List(prompts) { prompt in
        PromptRowView(prompt: prompt)
    }
    .modelContainer(container)
}
