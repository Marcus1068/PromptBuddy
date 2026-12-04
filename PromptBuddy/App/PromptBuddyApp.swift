//
//  PromptBuddyApp.swift
//  PromptBuddy
//

import AppIntents
import SwiftData
import SwiftUI

@main
struct PromptBuddyApp: App {
    private let modelContainer: ModelContainer
    @State private var library: LibraryModel
    @State private var syncMonitor: CloudSyncMonitor
    @State private var themeStore = ThemeStore()

    init() {
        let (container, usesCloudKit) = PersistenceController.makeContainer()
        modelContainer = container
        let library = LibraryModel(modelContext: container.mainContext)
        library.assignMissingIdentifiers()
        // Shortcuts, Siri and Spotlight can launch the app without any window; register before anything else.
        AppDependencyManager.shared.add(dependency: library)
        PromptLinkRouter.handler = { link in library.open(link) }
        PromptLinkRouter.newPromptHandler = { library.startNewPrompt() }
        _library = State(initialValue: library)
        _syncMonitor = State(initialValue: CloudSyncMonitor(usesCloudKit: usesCloudKit))
    }

    var body: some Scene {
        Window("PromptBuddy", id: WindowID.main) {
            LibraryView()
                .windowFrameAutosave("PromptBuddy.MainWindow")
                .environment(library)
                .environment(syncMonitor)
                .themedWindow()
                .environment(themeStore)
        }
        .defaultSize(width: 1180, height: 760)
        .modelContainer(modelContainer)
        .commands {
            PromptCommands(library: library)
            AboutCommands()
        }

        Window("Über PromptBuddy", id: WindowID.about) {
            AboutView()
                .windowMinimizeBehavior(.disabled)
                .themedWindow()
                .environment(themeStore)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .restorationBehavior(.disabled)
        .defaultPosition(.center)
        .commandsRemoved()

        MenuBarExtra("PromptBuddy", systemImage: "text.bubble") {
            MenuBarPromptsView()
                .environment(library)
                .themedWindow()
                .environment(themeStore)
                .modelContainer(modelContainer)
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView()
                .environment(themeStore)
        }
    }
}
