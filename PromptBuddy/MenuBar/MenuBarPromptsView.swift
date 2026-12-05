//
//  MenuBarPromptsView.swift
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

/// The menu bar window: search prompts and copy them with one click.
struct MenuBarPromptsView: View {
    @Environment(LibraryModel.self) private var library
    @Environment(\.openWindow) private var openWindow
    @Query(filter: Prompt.inLibrary) private var prompts: [Prompt]
    @State private var searchText = ""
    @State private var promptToFill: Prompt?
    @State private var values: [String: String] = [:]
    @State private var copiedPrompt: Prompt?

    var body: some View {
        VStack(alignment: .leading) {
            if let prompt = promptToFill {
                MenuBarFillView(prompt: prompt, values: $values) {
                    library.copy(prompt, filledWith: values)
                    showCopied(prompt)
                    promptToFill = nil
                } onCancel: {
                    promptToFill = nil
                }
            } else {
                TextField("Prompts suchen", text: $searchText)
                    .textFieldStyle(.roundedBorder)

                List(results) { prompt in
                    Button {
                        copy(prompt)
                    } label: {
                        MenuBarPromptRow(
                            prompt: prompt,
                            isCopied: copiedPrompt == prompt,
                            searchText: searchText
                        )
                    }
                    .buttonStyle(.plain)
                }
                .listStyle(.plain)
                .overlay {
                    if results.isEmpty {
                        ContentUnavailableView.search(text: searchText)
                    }
                }
            }

            Divider()

            HStack {
                Button("PromptBuddy öffnen") {
                    openWindow(id: WindowID.main)
                    NSApplication.shared.activate()
                }
                SettingsLink {
                    Label("Einstellungen …", systemImage: "gearshape")
                        .labelStyle(.iconOnly)
                }
                .help("Einstellungen")
                Spacer()
                Button("Beenden") {
                    NSApplication.shared.terminate(nil)
                }
            }
            .buttonStyle(.borderless)
        }
        .padding()
        .frame(width: 380, height: 460)
    }

    private var results: [Prompt] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let matches = query.isEmpty ? prompts : prompts.filter { PromptFilter.matchesSearch($0, query: query) }
        return Array(PromptFilter.quickAccessOrder(matches).prefix(50))
    }

    private func copy(_ prompt: Prompt) {
        if prompt.placeholders.isEmpty {
            library.copy(prompt)
            showCopied(prompt)
        } else {
            values = PlaceholderDefinition.initialValues(
                for: prompt.placeholderDefinitions,
                remembered: library.rememberedPlaceholderValues(for: prompt.placeholders)
            )
            promptToFill = prompt
        }
    }

    private func showCopied(_ prompt: Prompt) {
        copiedPrompt = prompt
        Task {
            try? await Task.sleep(for: .seconds(1.5))
            if copiedPrompt == prompt {
                copiedPrompt = nil
            }
        }
    }
}
