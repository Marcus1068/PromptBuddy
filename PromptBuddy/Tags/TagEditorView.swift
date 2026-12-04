//
//  TagEditorView.swift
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

/// Shows a prompt's tags and lets the user add new ones.
///
/// Existing tags can be picked from the suggestions while typing or from the tag menu.
/// Picking a suggestion assigns the tag right away: its completion ends with a comma,
/// which the text field treats like Return.
struct TagEditorView: View {
    @Environment(LibraryModel.self) private var library
    @Query private var allTags: [PromptTag]
    @Bindable var prompt: Prompt
    @State private var newTagText = ""

    var body: some View {
        FlowLayout {
            ForEach(prompt.sortedTags) { tag in
                Button {
                    library.removeTag(tag, from: prompt)
                } label: {
                    Label(tag.name, systemImage: "xmark")
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .controlSize(.small)
                .tint(tag.color.color)
                .help("Tag „\(tag.name)“ entfernen")
            }

            AddExistingTagMenu(prompt: prompt, tags: availableTags)

            TextField("Tags hinzufügen …", text: $newTagText)
                .textFieldStyle(.plain)
                .frame(width: 160)
                .onSubmit(addTags)
                .macTextInputSuggestions {
                    ForEach(suggestions) { tag in
                        Label(tag.name, systemImage: "tag")
                            .macTextInputCompletion("\(tag.name),")
                    }
                }
                .onChange(of: newTagText) { _, text in
                    // Typed commas and picked suggestions both end a tag.
                    if text.contains(",") {
                        addTags()
                    }
                }
        }
    }

    /// Existing tags that aren't assigned yet.
    private var availableTags: [PromptTag] {
        TagStore.unassigned(allTags, for: prompt)
    }

    /// Up to eight existing tags that match the input.
    private var suggestions: [PromptTag] {
        Array(TagStore.unassigned(allTags, for: prompt, matching: newTagText).prefix(8))
    }

    private func addTags() {
        for name in TagNameNormalizer.split(newTagText) {
            library.addTag(named: name, to: prompt)
        }
        newTagText = ""
    }
}
