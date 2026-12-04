//
//  PromptBuddyiOSApp.swift
//  PromptBuddyiOS
//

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
        _library = State(initialValue: LibraryModel(modelContext: container.mainContext))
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
