//
//  SidebarView.swift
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

/// The left column: library sections, sequences and tags.
struct SidebarView: View {
    @Environment(LibraryModel.self) private var library
    @Query(filter: Prompt.inLibrary) private var prompts: [Prompt]
    @Query(filter: #Predicate<Prompt> { $0.deletedAt != nil }) private var trashedPrompts: [Prompt]
    @Query(sort: \PromptSequence.createdAt) private var sequences: [PromptSequence]
    @Query private var tags: [PromptTag]

    @State private var tagBeingRenamed: PromptTag?
    @State private var newTagName = ""
    @State private var sequencePendingDeletion: PromptSequence?
    @State private var sequenceBeingRenamed: PromptSequence?
    @State private var newSequenceName = ""

    var body: some View {
        @Bindable var library = library

        List(selection: $library.sidebarSelection) {
            Section("Bibliothek") {
                SidebarLabel("Alle Prompts", systemImage: "tray.full")
                    .badge(prompts.count)
                    .tag(SidebarItem.all)
                SidebarLabel("Favoriten", systemImage: "star")
                    .badge(prompts.count { $0.isFavorite })
                    .tag(SidebarItem.favorites)
                    .promptDropTarget(.favorites)
                SidebarLabel("Zuletzt verwendet", systemImage: "clock")
                    .tag(SidebarItem.recentlyUsed)
                SidebarLabel("Ohne Tags", systemImage: "tag.slash")
                    .badge(prompts.count { ($0.tags ?? []).isEmpty })
                    .tag(SidebarItem.untagged)
                SidebarLabel("Papierkorb", systemImage: "trash")
                    .badge(trashedPrompts.count)
                    .tag(SidebarItem.trash)
                    .contextMenu {
                        Button("Papierkorb leeren …", systemImage: "trash.slash", role: .destructive) {
                            library.isConfirmingEmptyTrash = true
                        }
                        .disabled(trashedPrompts.isEmpty)
                    }
            }

            SmartFolderSidebarSection(prompts: prompts)

            Section("Abläufe") {
                if sequences.isEmpty {
                    Text("Noch keine Abläufe. Mit „Neuer Ablauf“ legst du Prompts fest, die du nacheinander kopierst.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .selectionDisabled()
                }
                ForEach(sequences) { sequence in
                    SequenceSidebarRow(sequence: sequence)
                        .tag(SidebarItem.sequence(sequence.persistentModelID))
                        .promptDropTarget(.sequence(sequence))
                        .contextMenu {
                            Button("Ablauf starten", systemImage: "play") {
                                library.runningSequence = sequence
                            }
                            .disabled((sequence.steps ?? []).isEmpty)
                            Button("Umbenennen …", systemImage: "pencil") {
                                newSequenceName = sequence.name
                                sequenceBeingRenamed = sequence
                            }
                            Button("Ablauf exportieren …", systemImage: "square.and.arrow.down") {
                                library.export(sequence)
                            }
                            .disabled((sequence.steps ?? []).isEmpty)
                            SequenceShareLink(sequence: sequence)
                            Button("Ablauf drucken …", systemImage: "printer") {
                                PrintController.printDocument(PrintDocument(sequence: sequence))
                            }
                            Divider()
                            Button("Ablauf löschen …", systemImage: "trash", role: .destructive) {
                                sequencePendingDeletion = sequence
                            }
                        }
                }
            }

            if !tags.isEmpty {
                Section("Tags") {
                    ForEach(sortedTags) { tag in
                        TagSidebarRow(tag: tag)
                            .tag(SidebarItem.tag(tag.persistentModelID))
                            .promptDropTarget(.tag(tag))
                            .contextMenu {
                                TagContextMenu(tag: tag) {
                                    newTagName = tag.name
                                    tagBeingRenamed = tag
                                }
                            }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .safeAreaInset(edge: .bottom) {
            HStack {
                Button("Neuer Ablauf", systemImage: "plus") {
                    library.createSequence()
                }
                .buttonStyle(.borderless)
                .help("Neue Gruppe von Prompts anlegen, die nacheinander verwendet werden")
                Spacer()
                #if os(iOS)
                SidebarAppMenu()
                #endif
                SyncStatusView()
            }
            .padding()
        }
        .confirmationDialog(
            "Ablauf löschen?",
            isPresented: isConfirmingSequenceDeletion,
            presenting: sequencePendingDeletion
        ) { sequence in
            Button("Löschen", role: .destructive) {
                library.delete(sequence)
            }
        } message: { sequence in
            let name = sequence.displayName
            Text("„\(name)“ wird auf allen deinen Geräten gelöscht. Die Prompts darin bleiben erhalten.")
        }
        .alert("Ablauf umbenennen", isPresented: isRenamingSequence, presenting: sequenceBeingRenamed) { sequence in
            TextField("Name", text: $newSequenceName)
            Button("Umbenennen") {
                library.rename(sequence, to: newSequenceName)
            }
            Button("Abbrechen", role: .cancel) {}
        }
        .alert("Tag umbenennen", isPresented: isRenaming, presenting: tagBeingRenamed) { tag in
            TextField("Name", text: $newTagName)
            Button("Umbenennen") {
                library.rename(tag, to: newTagName)
            }
            Button("Abbrechen", role: .cancel) {}
        } message: { _ in
            Text("Gibt es den Namen schon, werden beide Tags zusammengeführt.")
        }
    }

    private var sortedTags: [PromptTag] {
        tags.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    private var isConfirmingSequenceDeletion: Binding<Bool> {
        Binding {
            sequencePendingDeletion != nil
        } set: { isPresented in
            if !isPresented { sequencePendingDeletion = nil }
        }
    }

    private var isRenamingSequence: Binding<Bool> {
        Binding {
            sequenceBeingRenamed != nil
        } set: { isPresented in
            if !isPresented { sequenceBeingRenamed = nil }
        }
    }

    private var isRenaming: Binding<Bool> {
        Binding {
            tagBeingRenamed != nil
        } set: { isPresented in
            if !isPresented { tagBeingRenamed = nil }
        }
    }
}
