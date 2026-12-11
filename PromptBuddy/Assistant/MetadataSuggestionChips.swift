//
//  MetadataSuggestionChips.swift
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

/// One button for the suggested title, one per suggested tag, and one for all of them.
struct MetadataSuggestionChips: View {
    @Environment(LibraryModel.self) private var library
    let suggestion: PromptMetadataSuggestion
    let prompt: Prompt

    var body: some View {
        let showsTitle = MetadataSuggestionModel.isOpenTitle(of: suggestion, for: prompt)
        let tags = MetadataSuggestionModel.openTags(of: suggestion, for: prompt)

        if !showsTitle && tags.isEmpty {
            Text("Alle Vorschläge übernommen.")
                .foregroundStyle(.secondary)
        } else {
            ScrollView(.horizontal) {
                HStack {
                    if showsTitle {
                        Button("Titel: \(suggestion.title)") {
                            prompt.title = suggestion.title
                        }
                        .help("Als Titel übernehmen")
                    }
                    ForEach(tags, id: \.self) { tag in
                        Button(tag, systemImage: "tag") {
                            library.addTag(named: tag, to: prompt)
                        }
                        .help("Tag hinzufügen")
                    }
                    if (showsTitle ? 1 : 0) + tags.count > 1 {
                        Button("Alle übernehmen") {
                            if showsTitle { prompt.title = suggestion.title }
                            for tag in tags {
                                library.addTag(named: tag, to: prompt)
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            .scrollIndicators(.hidden)
        }
    }
}
