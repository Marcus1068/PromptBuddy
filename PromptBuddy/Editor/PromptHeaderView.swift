//
//  PromptHeaderView.swift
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

/// Title, format and tags above the editor.
///
/// On iPhone, at the accessibility text sizes and for source code the tags go below the format picker, since both
/// don't fit side by side.
struct PromptHeaderView: View {
    @Environment(LibraryModel.self) private var library
    @Bindable var prompt: Prompt
    @State private var suggestions = MetadataSuggestionModel()
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    var body: some View {
        let formatAndTags = stacksTags
            ? AnyLayout(VStackLayout(alignment: .leading))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline))

        VStack(alignment: .leading) {
            HStack(alignment: .firstTextBaseline) {
                TextField("Titel", text: $prompt.title, prompt: Text("Ohne Titel"))
                    .textFieldStyle(.plain)
                    .font(.title2.bold())

                if library.assistant.isAvailable {
                    Button("Titel und Tags vorschlagen", systemImage: "sparkles") {
                        Task {
                            await suggestions.suggest(
                                for: prompt.content,
                                existingTags: library.tagStore.allTags().map(\.name),
                                assistant: library.assistant
                            )
                        }
                    }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                    .disabled(prompt.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        || suggestions.state == .loading)
                    .help("Titel und Tags auf dem Gerät vorschlagen lassen")
                }
            }

            if suggestions.state != .hidden {
                MetadataSuggestionBar(model: suggestions, prompt: prompt)
            }

            formatAndTags {
                PromptFormatPicker(prompt: prompt)

                TagEditorView(prompt: prompt)
            }
        }
        .onChange(of: prompt.persistentModelID) {
            suggestions.dismiss()
        }
    }

    /// Source code needs room for the language menu next to the format picker, so its tags go below.
    private var stacksTags: Bool {
        if prompt.format.isCode { return true }
        #if os(iOS)
        if horizontalSizeClass == .compact { return true }
        #endif
        return dynamicTypeSize.isAccessibilitySize
    }
}
