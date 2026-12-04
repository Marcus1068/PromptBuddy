//
//  PromptDraggableModifier.swift
//  PromptBuddy
//

import SwiftUI

/// Lets a prompt row be dragged onto a sequence, a tag or Favorites, or as text into another app.
struct PromptDraggableModifier: ViewModifier {
    let prompt: Prompt

    func body(content: Content) -> some View {
        if let item = PromptDragItem(prompt: prompt) {
            content.draggable(item)
        } else {
            content
        }
    }
}

extension View {
    /// Makes this view drag the prompt.
    func promptDraggable(_ prompt: Prompt) -> some View {
        modifier(PromptDraggableModifier(prompt: prompt))
    }
}
