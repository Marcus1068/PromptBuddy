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

    var body: some View {
        Color.clear
            .task {
                // Let the window and its columns settle before opening sheets.
                try? await Task.sleep(for: .milliseconds(600))
                apply()
            }
    }

    private func apply() {
        let content = ScreenshotContent.current
        let prompts = (try? library.modelContext.fetch(FetchDescriptor<Prompt>())) ?? []
        func prompt(_ title: String) -> Prompt? { prompts.first { $0.title == title } }

        library.rememberPlaceholderValues(content.filledValues)
        library.sidebarSelection = .all

        switch scene {
        case .library:
            library.selectedPrompt = prompt(content.featuredTitle)
            library.showsInspector = true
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
            library.selectedPrompt = prompt(content.sequenceSteps.last ?? "")
        }
    }
}
#endif
