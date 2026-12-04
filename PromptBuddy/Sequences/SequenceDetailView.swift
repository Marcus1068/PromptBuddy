//
//  SequenceDetailView.swift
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

/// The middle column for a sequence: name, description and the ordered steps.
struct SequenceDetailView: View {
    @Environment(LibraryModel.self) private var library
    @Bindable var sequence: PromptSequence

    var body: some View {
        @Bindable var library = library
        let steps = sequence.orderedSteps

        List(selection: $library.selectedStep) {
            Section {
                TextField("Name", text: $sequence.name, prompt: Text("Name des Ablaufs"))
                    .textFieldStyle(.plain)
                    .font(.title3.bold())
                TextField(
                    "Beschreibung",
                    text: $sequence.notes,
                    prompt: Text("Wofür ist dieser Ablauf?"),
                    axis: .vertical
                )
                    .textFieldStyle(.plain)
                    .foregroundStyle(.secondary)
            }
            .listRowBackground(ThemedRowBackground())
            .listRowSeparator(.hidden)

            Section("Schritte") {
                ForEach(steps.enumerated(), id: \.element.persistentModelID) { index, step in
                    SequenceStepRow(step: step, number: index + 1)
                        .tag(step)
                        .listRowBackground(ThemedRowBackground(isSelected: library.selectedStep == step))
                        .listRowSeparator(.hidden)
                        .contextMenu {
                            if let prompt = step.prompt {
                                Button("Kopieren", systemImage: "doc.on.doc") {
                                    library.copy(prompt)
                                }
                            }
                            Button("Aus Ablauf entfernen", systemImage: "minus.circle", role: .destructive) {
                                library.removeStep(step)
                            }
                        }
                }
                .onMove { source, destination in
                    library.moveSteps(in: sequence, from: source, to: destination)
                }
                .iOSOnDelete { offsets in
                    for step in offsets.map({ steps[$0] }) {
                        library.removeStep(step)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .overlay {
            if steps.isEmpty {
                ContentUnavailableView {
                    Label("Noch keine Schritte", systemImage: "list.number")
                } description: {
                    Text(
                        """
                        Füge Prompts in der Reihenfolge hinzu, in der du sie verwenden möchtest. \
                        Die Reihenfolge lässt sich per Drag & Drop ändern.
                        """
                    )
                }
            }
        }
        .navigationTitle(sequence.displayName)
        .navigationSubtitle(Text("\(steps.count) Schritte"))
        .toolbar {
            ToolbarItemGroup {
                AddStepMenu(sequence: sequence)
                Button("Ablauf starten", systemImage: "play.fill") {
                    library.runningSequence = sequence
                }
                .disabled(steps.isEmpty)
                .help("Schritt für Schritt kopieren")
            }
        }
        .macDeleteCommand {
            if let step = library.selectedStep {
                library.removeStep(step)
            }
        }
        .onChange(of: sequence.name) {
            sequence.updatedAt = .now
        }
    }
}
