//
//  RevisionDetailView.swift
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

import SwiftUI

/// One earlier version: what has changed since, or the whole text, and a button to restore it.
struct RevisionDetailView: View {
    @Environment(LibraryModel.self) private var library
    let revision: PromptRevision
    let prompt: Prompt
    @State private var showsChanges = true

    var body: some View {
        VStack(alignment: .leading) {
            Picker("Ansicht", selection: $showsChanges) {
                Text("Änderungen").tag(true)
                Text("Ganze Version").tag(false)
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            if revision.title != prompt.title {
                Text("Titel damals: \(revision.title.isEmpty ? String(localized: "Ohne Titel") : revision.title)")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            if revision.format != prompt.format {
                Text("Format damals: \(revision.format.displayName)")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            if showsChanges, revision.content == prompt.content {
                Text("Der Text ist seitdem gleich geblieben.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if showsChanges {
                Text("Rot steht nur in dieser Version, grün nur im aktuellen Text.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if showsChanges {
                        ForEach(TextDiff.lines(from: revision.content, to: prompt.content).enumerated(), id: \.offset) {
                            DiffLineView(line: $0.element)
                        }
                    } else {
                        Text(revision.content)
                            .textSelection(.enabled)
                    }
                }
                .font(.body.monospaced())
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .navigationTitle(revision.createdAt.formatted(date: .abbreviated, time: .shortened))
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Wiederherstellen", systemImage: "arrow.uturn.backward") {
                    library.restore(revision, to: prompt)
                    library.historyPrompt = nil
                }
                .help("Diese Version übernehmen. Der aktuelle Stand bleibt im Verlauf.")
            }
        }
    }
}
