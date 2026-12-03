//
//  MenuBarPromptRow.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// A prompt in the menu bar list. Shows a checkmark right after copying.
struct MenuBarPromptRow: View {
    let prompt: Prompt
    let isCopied: Bool

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(prompt.displayTitle)
                    .lineLimit(1)
                Text(prompt.previewText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            if isCopied {
                Label("Kopiert", systemImage: "checkmark.circle.fill")
                    .labelStyle(.iconOnly)
                    .foregroundStyle(.green)
            } else if !prompt.placeholders.isEmpty {
                Label("Hat Platzhalter", systemImage: "curlybraces")
                    .labelStyle(.iconOnly)
                    .foregroundStyle(.secondary)
            } else if prompt.isFavorite {
                Label("Favorit", systemImage: "star.fill")
                    .labelStyle(.iconOnly)
                    .foregroundStyle(.yellow)
            }
        }
        .contentShape(.rect)
    }
}
