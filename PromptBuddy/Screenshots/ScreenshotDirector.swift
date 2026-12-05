//
//  ScreenshotDirector.swift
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

#if DEBUG
import SwiftData
import SwiftUI

/// Puts the library window into the state of a screenshot scene once it is on screen.
struct ScreenshotDirector: View {
    let scene: ScreenshotScene
    @Environment(LibraryModel.self) private var library
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    /// The width of the library window, to leave out the inspector where it would squeeze the editor.
    @State private var width: CGFloat = 0

    var body: some View {
        Color.clear
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.width
            } action: { newWidth in
                width = newWidth
            }
            .task {
                // Let the window and its columns settle before opening sheets.
                try? await Task.sleep(for: .milliseconds(600))
                apply()
            }
    }

    /// Whether only one column fits, as on iPhone.
    private var isCompact: Bool {
        #if os(iOS)
        horizontalSizeClass == .compact
        #else
        false
        #endif
    }

    private func apply() {
        let content = ScreenshotContent.current
        let prompts = (try? library.modelContext.fetch(FetchDescriptor<Prompt>())) ?? []
        func prompt(_ title: String) -> Prompt? { prompts.first { $0.title == title } }

        library.rememberPlaceholderValues(content.filledValues)
        library.sidebarSelection = .all

        switch scene {
        case .library:
            // On iPhone the list is the library; selecting a prompt would cover it with the editor.
            guard !isCompact else { return }
            library.selectedPrompt = prompt(content.featuredTitle)
            library.showsInspector = width >= 1100
        case .fill:
            library.selectedPrompt = prompt(content.fillTitle)
            if let fillPrompt = prompt(content.fillTitle) {
                library.fillRequest = PlaceholderFillRequest(prompt: fillPrompt, action: .copy)
            }
        case .sequence:
            let sequence = try? library.modelContext.fetch(FetchDescriptor<PromptSequence>()).first
            library.selectedPrompt = prompt(content.sequenceSteps.first ?? "")
            library.runningSequence = sequence
        case .history:
            library.selectedPrompt = prompt(content.historyTitle)
            library.historyPrompt = prompt(content.historyTitle)
        case .search:
            library.searchText = content.searchText
            guard !isCompact else { return }
            library.selectedPrompt = prompt(content.sequenceSteps.last ?? "")
        }
    }
}
#endif
