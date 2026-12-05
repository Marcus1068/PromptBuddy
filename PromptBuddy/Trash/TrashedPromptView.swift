//
//  TrashedPromptView.swift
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

/// The right column for a prompt in the trash: its text, read-only, with buttons to restore it or delete it for good.
struct TrashedPromptView: View {
    @Environment(LibraryModel.self) private var library
    let prompt: Prompt

    var body: some View {
        VStack(alignment: .leading) {
            TrashedPromptBanner(prompt: prompt)

            EditorSurface {
                ScrollView {
                    Text(prompt.content)
                        .font(.body.monospaced())
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                }
            }
        }
        .padding()
        .themedBackground()
        .navigationTitle(prompt.displayTitle)
        .toolbar {
            ToolbarItemGroup {
                Button("Wiederherstellen", systemImage: "arrow.uturn.backward") {
                    library.restoreFromTrash(prompt)
                }
                .help("Prompt zurück in die Bibliothek legen")
                Button("Endgültig löschen …", systemImage: "trash.slash", role: .destructive) {
                    library.promptPendingDeletion = prompt
                }
            }
        }
    }
}

#Preview {
    let container = PreviewSampleData.makeContainer()
    let prompts = (try? container.mainContext.fetch(FetchDescriptor<Prompt>())) ?? []
    NavigationStack {
        if let prompt = prompts.first {
            TrashedPromptView(prompt: prompt)
                .onAppear { prompt.deletedAt = .now }
        }
    }
    .environment(LibraryModel(modelContext: container.mainContext))
    .themedWindow()
    .environment(ThemeStore())
    .modelContainer(container)
    .frame(width: 600, height: 400)
}
