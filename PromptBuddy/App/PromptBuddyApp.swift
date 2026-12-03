//
//  PromptBuddyApp.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

@main
struct PromptBuddyApp: App {
    private let modelContainer: ModelContainer
    @State private var library: LibraryModel

    init() {
        let container = PersistenceController.makeContainer()
        modelContainer = container
        _library = State(initialValue: LibraryModel(modelContext: container.mainContext))
    }

    var body: some Scene {
        Window("PromptBuddy", id: WindowID.main) {
            LibraryView()
                .environment(library)
        }
        .modelContainer(modelContainer)
        .commands {
            PromptCommands(library: library)
        }

        MenuBarExtra("PromptBuddy", systemImage: "text.bubble") {
            MenuBarPromptsView()
                .environment(library)
                .modelContainer(modelContainer)
        }
        .menuBarExtraStyle(.window)
    }
}
