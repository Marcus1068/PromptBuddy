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
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    var body: some View {
        @Bindable var library = library
        let prompts = library.visiblePrompts(from: allPrompts)

        List(selection: $library.selectedPrompt) {
            ForEach(prompts) { prompt in
                PromptRowView(prompt: prompt, searchText: library.searchText)
                    .promptDraggable(prompt)
                    .tag(prompt)
                    .listRowBackground(ThemedRowBackground(isSelected: library.selectedPrompt == prompt))
                    .listRowSeparator(.hidden)
                    .contextMenu {
                        PromptContextMenu(prompt: prompt)
                    }
                    .iOSSwipeToDelete {
                        library.promptPendingDeletion = prompt
                    }
            }
        }
        .scrollContentBackground(.hidden)
        // A new prompt is inserted empty and gets its preview line once text is typed: both change the row height.
        .macRebuild(when: [prompts.count, prompts.count { $0.content.isEmpty }])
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
                .iOSIconOnlyLabel()
                .help("Neuen Prompt aus der Zwischenablage anlegen")
                Button("Neuer Prompt", systemImage: "square.and.pencil") {
                    library.createPrompt()
                }
                .platformHelp(mac: "Neuer Prompt (⌘N)", iOS: "Neuer Prompt")
            }
        }
        .macDeleteCommand {
            library.promptPendingDeletion = library.selectedPrompt
        }
        .dropDestination(for: URL.self) { urls, _ in
            library.importFiles(at: urls)
        }
        .onChange(of: prompts.map(\.persistentModelID), initial: true) {
            if restoresSelection { library.restoreSelection(from: prompts) }
        }
        .onChange(of: library.sidebarSelection) {
            if restoresSelection { library.restoreSelection(from: prompts) }
        }
    }

    /// Whether the last selected prompt comes back by itself. Not on iPhone: there a selection opens the editor,
    /// so going back to the sidebar or a synced change would push it again.
    private var restoresSelection: Bool {
        #if os(iOS)
        horizontalSizeClass != .compact
        #else
        true
        #endif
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
