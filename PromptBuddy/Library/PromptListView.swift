//
//  PromptListView.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// The filtered and sorted list of prompts.
struct PromptListView: View {
    @Environment(LibraryModel.self) private var library
    @Query private var allPrompts: [Prompt]
    @Query private var tags: [PromptTag]

    var body: some View {
        @Bindable var library = library
        let prompts = library.visiblePrompts(from: allPrompts)

        List(selection: $library.selectedPrompt) {
            ForEach(prompts) { prompt in
                PromptRowView(prompt: prompt)
                    .tag(prompt)
                    .contextMenu {
                        PromptContextMenu(prompt: prompt)
                    }
            }
        }
        .scrollContentBackground(.hidden)
        .overlay {
            if prompts.isEmpty {
                PromptListEmptyView(isSearching: !library.searchText.isEmpty || !library.searchTokens.isEmpty)
            }
        }
        .navigationTitle(title)
        .navigationSubtitle(Text("\(prompts.count) Prompts"))
        .toolbar {
            ToolbarItemGroup {
                SortMenu()
                PasteButton(payloadType: String.self) { strings in
                    Task { @MainActor in
                        library.createPrompt(fromPastedText: strings.joined(separator: "\n"))
                    }
                }
                .help("Neuen Prompt aus der Zwischenablage anlegen")
                Button("Neuer Prompt", systemImage: "square.and.pencil") {
                    library.createPrompt()
                }
                .help("Neuer Prompt (⌘N)")
            }
        }
        .onDeleteCommand {
            library.promptPendingDeletion = library.selectedPrompt
        }
        .dropDestination(for: URL.self) { urls, _ in
            library.importFiles(at: urls)
        }
        .onChange(of: prompts.map(\.persistentModelID), initial: true) {
            library.restoreSelection(from: prompts)
        }
        .onChange(of: library.sidebarSelection) {
            library.restoreSelection(from: prompts)
        }
    }

    private var title: String {
        switch library.sidebarSelection {
        case .all, .sequence, nil:
            String(localized: "Alle Prompts")
        case .favorites:
            String(localized: "Favoriten")
        case .recentlyUsed:
            String(localized: "Zuletzt verwendet")
        case .untagged:
            String(localized: "Ohne Tags")
        case .tag(let id):
            tags.first { $0.persistentModelID == id }?.name ?? String(localized: "Tag")
        }
    }
}
