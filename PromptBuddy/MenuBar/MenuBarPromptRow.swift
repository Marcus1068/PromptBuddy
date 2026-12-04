//
//  MenuBarPromptRow.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// A prompt in the menu bar list. Shows a checkmark right after copying.
/// Matches of the search are marked like with a highlighter pen.
struct MenuBarPromptRow: View {
    let prompt: Prompt
    let isCopied: Bool
    var searchText = ""

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(SearchHighlighter.highlighted(prompt.displayTitle, query: searchText))
                    .lineLimit(1)
                Text(SearchHighlighter.highlighted(prompt.previewText(around: searchText), query: searchText))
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
