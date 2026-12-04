//
//  LibraryModel+SelectionMemory.swift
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

/// Remembers the last selected prompt across launches and sidebar changes.
extension LibraryModel {
    /// The identifier of the prompt the user selected last, saved in `UserDefaults`.
    var rememberedPromptID: PersistentIdentifier? {
        guard let data = defaults.data(forKey: SelectionKeys.lastSelectedPrompt) else { return nil }
        return try? JSONDecoder().decode(PersistentIdentifier.self, from: data)
    }

    /// Selects the remembered prompt if nothing is selected and it is part of `visiblePrompts`.
    ///
    /// Call this whenever the list changes: after launch, after switching the sidebar,
    /// or when a synced prompt arrives later.
    func restoreSelection(from visiblePrompts: [Prompt]) {
        guard selectedPrompt == nil, let id = rememberedPromptID else { return }
        if let prompt = visiblePrompts.first(where: { $0.persistentModelID == id }) {
            selectedPrompt = prompt
        }
    }

    /// Saves the current selection. Clearing the selection keeps the remembered prompt,
    /// so it comes back when the user returns to a list that contains it.
    func rememberSelectedPrompt() {
        guard let selectedPrompt,
              let data = try? JSONEncoder().encode(selectedPrompt.persistentModelID) else { return }
        defaults.set(data, forKey: SelectionKeys.lastSelectedPrompt)
    }

    /// Forgets the remembered prompt if it is `prompt`, for example because it is being deleted.
    func forgetRememberedPrompt(_ prompt: Prompt) {
        if rememberedPromptID == prompt.persistentModelID {
            defaults.removeObject(forKey: SelectionKeys.lastSelectedPrompt)
        }
    }
}

private enum SelectionKeys {
    static let lastSelectedPrompt = "library.lastSelectedPrompt"
}
