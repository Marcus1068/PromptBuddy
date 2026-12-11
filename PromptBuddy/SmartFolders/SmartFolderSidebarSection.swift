//
//  SmartFolderSidebarSection.swift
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

import SwiftData
import SwiftUI

/// The smart folders in the sidebar, each with the number of prompts it holds.
struct SmartFolderSidebarSection: View {
    @Environment(LibraryModel.self) private var library
    let prompts: [Prompt]

    var body: some View {
        Section {
            let folders = library.smartFolders.sortedFolders
            if folders.isEmpty {
                Text("Noch keine intelligenten Ordner. Sie sammeln Prompts nach Regeln, etwa alle Code-Einträge.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .selectionDisabled()
            }
            ForEach(folders) { folder in
                SidebarLabel(verbatim: folder.displayName, systemImage: folder.symbolName)
                    .badge(prompts.count { folder.matches($0) })
                    .tag(SidebarItem.smartFolder(folder.id))
                    .contextMenu {
                        Button("Bearbeiten …", systemImage: "pencil") {
                            library.edit(folder)
                        }
                        Divider()
                        Button("Ordner löschen", systemImage: "trash", role: .destructive) {
                            library.delete(folder)
                        }
                    }
            }
        } header: {
            HStack {
                Text("Intelligente Ordner")
                Spacer()
                Button("Neuer intelligenter Ordner", systemImage: "plus") {
                    library.startNewSmartFolder()
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .help("Neuen intelligenten Ordner anlegen")
            }
        }
    }
}
