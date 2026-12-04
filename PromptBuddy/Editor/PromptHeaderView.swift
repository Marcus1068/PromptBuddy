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
/// On iPhone and at the accessibility text sizes the tags go below the format picker, since both don't fit side
/// by side.
struct PromptHeaderView: View {
    @Bindable var prompt: Prompt
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    var body: some View {
        let formatAndTags = stacksTags
            ? AnyLayout(VStackLayout(alignment: .leading))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline))

        VStack(alignment: .leading) {
            TextField("Titel", text: $prompt.title, prompt: Text("Ohne Titel"))
                .textFieldStyle(.plain)
                .font(.title2.bold())

            formatAndTags {
                Picker("Format", selection: $prompt.format) {
                    ForEach(PromptFormat.allCases) { format in
                        Text(format.displayName).tag(format)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()

                TagEditorView(prompt: prompt)
            }
        }
    }

    private var stacksTags: Bool {
        #if os(iOS)
        if horizontalSizeClass == .compact { return true }
        #endif
        return dynamicTypeSize.isAccessibilitySize
    }
}
