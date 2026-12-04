//
//  SinglePromptEmptyContent.swift
//  PromptBuddyWidgets
//

import SwiftUI

/// The single prompt widget before a prompt is chosen, or after the chosen one was deleted.
struct SinglePromptEmptyContent: View {
    let isLockScreen: Bool

    var body: some View {
        VStack(alignment: .leading) {
            Label("Ein Prompt", systemImage: "text.bubble")
                .font(.caption)
                .bold()
                .foregroundStyle(.tint)
            Text(
                isLockScreen
                    ? "Prompt in den Widget-Einstellungen wählen."
                    : "Halte das Widget gedrückt und wähle einen Prompt."
            )
            .font(.caption)
            .foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
