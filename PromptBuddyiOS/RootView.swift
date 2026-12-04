//
//  RootView.swift
//  PromptBuddyiOS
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

/// The library plus the sheets that are separate windows on the Mac.
struct RootView: View {
    @Environment(AppPresentationState.self) private var appState

    var body: some View {
        @Bindable var appState = appState

        LibraryView()
            .sheet(isPresented: $appState.showsSettings) {
                SettingsSheet()
            }
            .sheet(isPresented: $appState.showsAbout) {
                AboutSheet()
            }
    }
}

#Preview {
    let container = PreviewSampleData.makeContainer()
    RootView()
        .environment(LibraryModel(modelContext: container.mainContext))
        .environment(CloudSyncMonitor(usesCloudKit: false))
        .environment(AppPresentationState())
        .themedWindow()
        .environment(ThemeStore())
        .modelContainer(container)
}

#Preview("Editor") {
    let container = PreviewSampleData.makeContainer()
    let prompts = (try? container.mainContext.fetch(FetchDescriptor<Prompt>(sortBy: [SortDescriptor(\.title)]))) ?? []
    NavigationStack {
        if let prompt = prompts.first {
            PromptEditorView(prompt: prompt)
        }
    }
    .environment(LibraryModel(modelContext: container.mainContext))
    .themedWindow()
    .environment(ThemeStore())
    .modelContainer(container)
}
