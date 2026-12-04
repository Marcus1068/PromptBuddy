//
//  PromptBuddyiOSApp.swift
//  PromptBuddyiOS
//

import AppIntents
import SwiftData
import SwiftUI

/// The iPhone and iPad app. It shares the library, editor, sequences and the iCloud store with the Mac app.
@main
struct PromptBuddyiOSApp: App {
    private let modelContainer: ModelContainer
    @State private var library: LibraryModel
    @State private var syncMonitor: CloudSyncMonitor
    @State private var themeStore = ThemeStore()
    @State private var appState = AppPresentationState()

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
        WindowGroup {
            RootView()
                .environment(library)
                .environment(syncMonitor)
                .environment(appState)
                .themedWindow()
                .environment(themeStore)
        }
        .modelContainer(modelContainer)
        .commands {
            PromptCommands(library: library)
            AppInfoCommands(appState: appState)
        }
    }
}
