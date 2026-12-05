//
//  RevisionHistorySheet.swift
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

/// The earlier versions of a prompt, newest first. Each one can be compared with the current text and restored.
struct RevisionHistorySheet: View {
    @Environment(\.dismiss) private var dismiss
    let prompt: Prompt
    @State private var path: [PromptRevision] = []

    var body: some View {
        NavigationStack(path: $path) {
            let revisions = prompt.sortedRevisions
            List(revisions) { revision in
                NavigationLink(value: revision) {
                    RevisionRow(revision: revision, current: prompt.snapshot)
                }
            }
            .overlay {
                if revisions.isEmpty {
                    ContentUnavailableView {
                        Label("Noch keine früheren Versionen", systemImage: "clock.arrow.circlepath")
                    } description: {
                        Text(
                            """
                            Bevor du einen Prompt bearbeitest, merkt sich PromptBuddy den bisherigen Stand, \
                            bis zu \(RevisionPolicy.limit) Versionen.
                            """
                        )
                    }
                }
            }
            .navigationTitle("Versionsverlauf")
            .navigationSubtitle(prompt.displayTitle)
            .navigationDestination(for: PromptRevision.self) { revision in
                RevisionDetailView(revision: revision, prompt: prompt)
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") {
                        dismiss()
                    }
                }
            }
        }
        #if os(macOS)
        .frame(minWidth: 560, minHeight: 460)
        #endif
        #if DEBUG
        .task {
            // App Store screenshots show the comparison with the newest earlier version.
            if ScreenshotMode.scene == .history, path.isEmpty, let newest = prompt.sortedRevisions.first {
                path = [newest]
            }
        }
        #endif
    }
}

#Preview {
    let container = PreviewSampleData.makeContainer()
    let prompts = (try? container.mainContext.fetch(FetchDescriptor<Prompt>())) ?? []
    if let prompt = prompts.first {
        RevisionHistorySheet(prompt: prompt)
            .environment(LibraryModel(modelContext: container.mainContext))
            .modelContainer(container)
    }
}
