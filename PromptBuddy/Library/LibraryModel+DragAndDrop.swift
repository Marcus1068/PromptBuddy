//
//  LibraryModel+DragAndDrop.swift
//  PromptBuddy
//

import Foundation

/// Dropping prompts on sidebar entries.
extension LibraryModel {
    /// Applies dropped prompts to a sidebar entry.
    /// - Returns: Whether any of the prompts was found, which tells the system the drop succeeded.
    @discardableResult
    func drop(_ items: [PromptDragItem], on target: PromptDropTarget) -> Bool {
        let prompts = items.compactMap { prompt(withUUID: $0.promptID) }
        guard !prompts.isEmpty else { return false }

        switch target {
        case .favorites:
            for prompt in prompts {
                prompt.isFavorite = true
            }
        case .sequence(let sequence):
            for prompt in prompts {
                append(prompt, to: sequence)
            }
        case .tag(let tag):
            for prompt in prompts where !(prompt.tags ?? []).contains(tag) {
                tagStore.add(tag, to: prompt)
                prompt.touch()
            }
        }
        save()
        return true
    }
}
