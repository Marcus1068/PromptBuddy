//
//  PromptEntity+Prompt.swift
//  PromptBuddy
//

import Foundation

extension PromptEntity {
    /// The entity for a stored prompt, or `nil` while the prompt has no `uuid` yet.
    init?(prompt: Prompt) {
        guard let id = prompt.uuid else { return nil }
        self.init(
            id: id,
            title: prompt.displayTitle,
            content: prompt.content,
            preview: prompt.previewText,
            tags: prompt.sortedTags.map(\.name),
            isFavorite: prompt.isFavorite,
            hasPlaceholders: !prompt.placeholders.isEmpty
        )
    }
}
