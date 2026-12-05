//
//  PromptDetailView.swift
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

/// The right column: the editor for the selected prompt, or a placeholder.
struct PromptDetailView: View {
    @Environment(LibraryModel.self) private var library

    var body: some View {
        if let prompt = library.detailPrompt, prompt.isTrashed {
            TrashedPromptView(prompt: prompt)
                .id(prompt.persistentModelID)
        } else if let prompt = library.detailPrompt {
            PromptEditorView(prompt: prompt)
                .id(prompt.persistentModelID)
        } else {
            ContentUnavailableView {
                Label {
                    Text("Kein Prompt ausgewählt")
                } icon: {
                    Image(systemName: "text.bubble.fill")
                        .foregroundStyle(.tint)
                        .symbolRenderingMode(.hierarchical)
                }
            } description: {
                #if os(iOS)
                Text("Wähle einen Prompt aus oder lege mit dem Stift-Symbol einen neuen an.")
                #else
                Text("Wähle einen Prompt aus oder lege mit ⌘N einen neuen an.")
                #endif
            }
            .themedBackground()
        }
    }
}
