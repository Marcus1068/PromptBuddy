//
//  LibraryModel+SelectionMemory.swift
//  PromptBuddy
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
