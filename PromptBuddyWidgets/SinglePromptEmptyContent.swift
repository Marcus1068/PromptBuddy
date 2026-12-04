//
//  SinglePromptEmptyContent.swift
//  PromptBuddyWidgets
//

import SwiftUI

/// The single prompt widget before a prompt is chosen, or after the chosen one was deleted.
struct SinglePromptEmptyContent: View {
    let isLockScreen: Bool
    /// Whether a prompt was chosen but has since been deleted.
    let isPromptDeleted: Bool

    var body: some View {
        VStack(alignment: .leading) {
            Label("Ein Prompt", systemImage: isPromptDeleted ? "exclamationmark.triangle" : "text.bubble")
                .font(.caption)
                .bold()
                .foregroundStyle(.tint)
            Text(message)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var message: LocalizedStringResource {
        switch (isPromptDeleted, isLockScreen) {
        case (true, true):
            "Prompt gelöscht. Anderen in den Widget-Einstellungen wählen."
        case (true, false):
            "Dieser Prompt wurde gelöscht. Halte das Widget gedrückt und wähle einen anderen."
        case (false, true):
            "Prompt in den Widget-Einstellungen wählen."
        case (false, false):
            "Halte das Widget gedrückt und wähle einen Prompt."
        }
    }
}
