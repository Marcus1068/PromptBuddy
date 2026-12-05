//
//  LibraryModel+Trash.swift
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
import SwiftData

/// Moving prompts to the trash, bringing them back and deleting them for good.
extension LibraryModel {
    /// Moves a prompt to the trash. It disappears from lists, sequences, widgets and Spotlight until restored.
    func moveToTrash(_ prompt: Prompt) {
        guard !prompt.isTrashed else { return }
        forgetRememberedPrompt(prompt)
        if selectedPrompt == prompt { selectedPrompt = nil }
        if selectedStep?.prompt == prompt { selectedStep = nil }
        prompt.deletedAt = .now
        save()
    }

    /// Puts a prompt from the trash back into the library, in the sequences it belonged to.
    func restoreFromTrash(_ prompt: Prompt) {
        guard prompt.isTrashed else { return }
        prompt.deletedAt = nil
        save()
        if sidebarSelection == .trash { selectedPrompt = nil }
    }

    /// Asks before deleting a prompt: one in the library goes to the trash right away, one in the trash is
    /// deleted for good after a confirmation.
    func requestDeletion(of prompt: Prompt?) {
        guard let prompt else { return }
        if prompt.isTrashed {
            promptPendingDeletion = prompt
        } else {
            moveToTrash(prompt)
        }
    }

    /// Deletes every prompt in the trash for good.
    func emptyTrash() {
        let trashed = (try? modelContext.fetch(FetchDescriptor<Prompt>(predicate: #Predicate { $0.deletedAt != nil })))
        for prompt in trashed ?? [] {
            delete(prompt, saving: false)
        }
        save()
    }

    /// Deletes the prompts whose time in the trash is over. Runs at launch.
    func purgeExpiredTrash(now: Date = .now) {
        let trashed = (try? modelContext.fetch(FetchDescriptor<Prompt>(predicate: #Predicate { $0.deletedAt != nil })))
            ?? []
        let expired = PromptTrash.expiredIndices(of: trashed.map(\.deletedAt), now: now).map { trashed[$0] }
        guard !expired.isEmpty else { return }
        for prompt in expired {
            delete(prompt, saving: false)
        }
        save()
    }
}
