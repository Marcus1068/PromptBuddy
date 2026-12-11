//
//  SmartFolderEditorSheet.swift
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

/// Edits the name, symbol and rules of a smart folder and shows how many prompts match while editing.
struct SmartFolderEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(LibraryModel.self) private var library
    @Query(filter: Prompt.inLibrary) private var prompts: [Prompt]
    @State private var folder: SmartFolder
    private let isNew: Bool

    init(folder: SmartFolder) {
        _folder = State(initialValue: folder)
        isNew = folder.name.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $folder.name, prompt: Text("Zum Beispiel: Swift, kürzlich benutzt"))
                    Picker("Symbol", selection: $folder.symbolName) {
                        ForEach(SmartFolder.symbolNames, id: \.self) { name in
                            Image(systemName: name)
                                .accessibilityLabel(name)
                                .tag(name)
                        }
                    }
                }

                Section {
                    Picker("Passend, wenn", selection: $folder.matchesAll) {
                        Text("alle Bedingungen erfüllt sind").tag(true)
                        Text("eine Bedingung erfüllt ist").tag(false)
                    }
                    ForEach($folder.conditions) { $condition in
                        SmartFolderConditionRow(condition: $condition) {
                            folder.conditions.removeAll { $0.id == condition.id }
                        }
                    }
                    Button("Bedingung hinzufügen", systemImage: "plus") {
                        folder.conditions.append(SmartFolderCondition(kind: .tag))
                    }
                } header: {
                    Text("Bedingungen")
                } footer: {
                    Text("\(prompts.count { folder.matches($0) }) Prompts passen.")
                        .foregroundStyle(.secondary)
                }
            }
            .formStyle(.grouped)
            .navigationTitle(isNew ? "Neuer intelligenter Ordner" : "Intelligenter Ordner")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern") {
                        library.save(folder)
                        dismiss()
                    }
                    .disabled(folder.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        #if os(macOS)
        .frame(minWidth: 520, minHeight: 440)
        #endif
    }
}
