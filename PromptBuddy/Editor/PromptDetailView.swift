//
//  PromptDetailView.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// The right column: the editor for the selected prompt, or a placeholder.
struct PromptDetailView: View {
    @Environment(LibraryModel.self) private var library

    var body: some View {
        if let prompt = library.detailPrompt {
            PromptEditorView(prompt: prompt)
                .id(prompt.persistentModelID)
        } else {
            ContentUnavailableView {
                Label("Kein Prompt ausgewählt", systemImage: "text.bubble")
            } description: {
                Text("Wähle einen Prompt aus oder lege mit ⌘N einen neuen an.")
            }
        }
    }
}
