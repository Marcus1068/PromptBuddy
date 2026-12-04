//
//  PromptBuddyiOSApp.swift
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
