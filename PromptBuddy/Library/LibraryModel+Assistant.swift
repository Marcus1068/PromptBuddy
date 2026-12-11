//
//  LibraryModel+Assistant.swift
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

/// Taking over suggestions of the writing help.
extension LibraryModel {
    /// Replaces the text of a prompt with an improved wording. The previous text is kept as a version first, so it
    /// can be restored from the history.
    func applyImprovement(_ text: String, to prompt: Prompt) {
        guard text != prompt.content else { return }
        addRevision(of: prompt.snapshot, to: prompt)
        prompt.content = text
        prompt.touch()
        save()
        if revisionSession?.promptID == prompt.persistentModelID {
            beginEditing(prompt)
        }
    }

    /// Gives imported prompts a suggested title and tags, one after another, if that's turned on in the settings.
    /// A title the person changed in the meantime stays.
    @discardableResult
    func suggestMetadataForImported(_ prompts: [Prompt]) -> Task<Void, Never>? {
        guard !prompts.isEmpty, assistant.isAvailable,
              AssistantSettings.suggestsMetadataOnImport(in: defaults) else { return nil }
        pendingMetadataSuggestions = prompts.count
        return Task {
            for (index, prompt) in prompts.enumerated() {
                let originalTitle = prompt.title
                let existingTags = tagStore.allTags().map(\.name)
                let suggestion = try? await assistant.suggestMetadata(for: prompt.content, existingTags: existingTags)
                if let suggestion,
                   prompt.modelContext != nil {
                    if prompt.title == originalTitle, !suggestion.title.isEmpty {
                        prompt.title = suggestion.title
                    }
                    for tag in suggestion.tags {
                        addTag(named: tag, to: prompt)
                    }
                }
                pendingMetadataSuggestions = prompts.count - index - 1
            }
            pendingMetadataSuggestions = nil
            save()
        }
    }
}
