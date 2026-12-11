//
//  PromptImprovementSheet.swift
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

/// Shows a better wording of a prompt next to the original and takes it over on request.
/// The original stays in the version history.
struct PromptImprovementSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(LibraryModel.self) private var library
    let prompt: Prompt
    @State private var model: PromptImprovementModel

    init(prompt: Prompt, assistant: any PromptAssisting) {
        self.prompt = prompt
        _model = State(initialValue: PromptImprovementModel(
            original: prompt.content,
            format: prompt.format,
            assistant: assistant
        ))
    }

    var body: some View {
        NavigationStack {
            Group {
                switch model.state {
                case .loading:
                    ProgressView("Der Vorschlag entsteht auf deinem Gerät …")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                case .failed(let message):
                    ContentUnavailableView {
                        Label("Kein Vorschlag", systemImage: "exclamationmark.triangle")
                    } description: {
                        Text(message)
                    }
                case .ready:
                    PromptImprovementComparison(model: model)
                }
            }
            .navigationTitle("Prompt verbessern")
            .navigationSubtitle(prompt.displayTitle)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Neuer Vorschlag", systemImage: "arrow.clockwise") {
                        Task { await model.generate() }
                    }
                    .disabled(model.state == .loading)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Übernehmen") {
                        if let improvement = model.improvement {
                            library.applyImprovement(improvement.text, to: prompt)
                        }
                        dismiss()
                    }
                    .disabled(!model.hasChanges)
                }
            }
        }
        #if os(macOS)
        .frame(minWidth: 600, minHeight: 520)
        #endif
        .task {
            await model.generate()
        }
    }
}
