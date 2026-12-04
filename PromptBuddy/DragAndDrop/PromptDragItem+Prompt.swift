//
//  PromptDragItem+Prompt.swift
//  PromptBuddy
//

import Foundation

extension PromptDragItem {
    /// The drag item for a prompt, or `nil` for a prompt that has no identifier yet.
    init?(prompt: Prompt) {
        guard let id = prompt.uuid else { return nil }
        self.init(promptID: id, content: prompt.content)
    }
}
