//
//  PromptContextMenu.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Context menu for a prompt in the list.
struct PromptContextMenu: View {
    @Environment(LibraryModel.self) private var library
    let prompt: Prompt

    var body: some View {
        Button("Kopieren", systemImage: "doc.on.doc") {
            library.copy(prompt)
        }
        PromptShareLink(prompt: prompt)
        Button(
            prompt.isFavorite
                ? String(localized: "Aus Favoriten entfernen")
                : String(localized: "Zu Favoriten hinzufügen"),
            systemImage: prompt.isFavorite ? "star.slash" : "star"
        ) {
            library.toggleFavorite(prompt)
        }
        AddToSequenceMenu(prompt: prompt)
        Button("Duplizieren", systemImage: "plus.square.on.square") {
            library.duplicate(prompt)
        }
        Button("Exportieren …", systemImage: "square.and.arrow.up") {
            library.export([prompt])
        }
        Divider()
        Button("Löschen …", systemImage: "trash", role: .destructive) {
            library.promptPendingDeletion = prompt
        }
    }
}
