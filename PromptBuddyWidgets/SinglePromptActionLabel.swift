//
//  SinglePromptActionLabel.swift
//  PromptBuddyWidgets
//

import SwiftUI

/// Says what a tap on the single prompt widget does, or confirms the copy.
struct SinglePromptActionLabel: View {
    let hasPlaceholders: Bool
    let isCopied: Bool

    var body: some View {
        Group {
            if isCopied {
                Label("Kopiert", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else if hasPlaceholders {
                Label("Ausfüllen", systemImage: "square.and.pencil")
                    .foregroundStyle(.tint)
            } else {
                Label("Kopieren", systemImage: "doc.on.doc")
                    .foregroundStyle(.tint)
            }
        }
        .font(.caption)
        .bold()
        .contentTransition(.symbolEffect(.replace))
    }
}
