//
//  SidebarAppMenu.swift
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
