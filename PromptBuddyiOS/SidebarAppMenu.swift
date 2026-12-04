//
//  SidebarAppMenu.swift
//  PromptBuddyiOS
//

import SwiftUI

/// Offers import, export, backups, Settings and About from the sidebar.
///
/// On the Mac these live in the menu bar. iPad shows the same commands in its menu bar with a keyboard,
/// but iPhone has none, so they're repeated here.
struct SidebarAppMenu: View {
    @Environment(LibraryModel.self) private var library
    /// Optional, so shared previews of the sidebar work without the app's state.
    @Environment(AppPresentationState.self) private var appState: AppPresentationState?

    var body: some View {
        if let appState {
            menu(appState)
        }
    }

    private func menu(_ appState: AppPresentationState) -> some View {
        Menu("Mehr", systemImage: "ellipsis.circle") {
            Section {
                Button("Importieren …", systemImage: "square.and.arrow.down") {
                    library.isImporterPresented = true
                }
                Button("Alle Prompts exportieren …", systemImage: "square.and.arrow.up") {
                    library.exportAllPrompts()
                }
            }

            Section {
                Button("Backup erstellen …", systemImage: "externaldrive.badge.plus") {
                    library.createBackup()
                }
                Button("Backup wiederherstellen …", systemImage: "clock.arrow.circlepath") {
                    library.isBackupRestorePresented = true
                }
            }

            Button("Einstellungen …", systemImage: "gearshape") {
                appState.showsSettings = true
            }
            Button("Über PromptBuddy", systemImage: "info.circle") {
                appState.showsAbout = true
            }
        }
        .labelStyle(.iconOnly)
    }
}
