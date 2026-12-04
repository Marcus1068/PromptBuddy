//
//  PromptDropTargetModifier.swift
//  PromptBuddy
//

import SwiftUI

/// Accepts prompts dropped on a sidebar row and highlights the row while a prompt hovers over it.
struct PromptDropTargetModifier: ViewModifier {
    @Environment(LibraryModel.self) private var library
    let target: PromptDropTarget
    @State private var isTargeted = false

    func body(content: Content) -> some View {
        content
            .dropDestination(for: PromptDragItem.self) { items, _ in
                library.drop(items, on: target)
            } isTargeted: { isTargeted = $0 }
            .overlay {
                if isTargeted {
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(.tint, lineWidth: 2)
                        .padding(-4)
                }
            }
    }
}

extension View {
    /// Lets prompts be dropped on this sidebar row.
    func promptDropTarget(_ target: PromptDropTarget) -> some View {
        modifier(PromptDropTargetModifier(target: target))
    }
}
