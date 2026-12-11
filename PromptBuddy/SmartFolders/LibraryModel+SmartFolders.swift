//
//  LibraryModel+SmartFolders.swift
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

import Foundation

/// Creating, editing and deleting smart folders.
extension LibraryModel {
    /// Opens the editor for a new smart folder, with a first condition to fill in.
    func startNewSmartFolder() {
        smartFolderDraft = SmartFolder(name: "", conditions: [SmartFolderCondition(kind: .tag)])
    }

    func edit(_ folder: SmartFolder) {
        smartFolderDraft = folder
    }

    /// Saves a new or changed folder and shows it.
    func save(_ folder: SmartFolder) {
        smartFolders.save(folder)
        sidebarSelection = .smartFolder(folder.id)
    }

    func delete(_ folder: SmartFolder) {
        if sidebarSelection == .smartFolder(folder.id) {
            sidebarSelection = .all
        }
        smartFolders.delete(folder.id)
    }
}
