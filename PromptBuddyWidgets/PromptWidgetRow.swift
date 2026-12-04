//
//  PromptWidgetRow.swift
//  PromptBuddyWidgets
//

import SwiftUI
import WidgetKit

/// One prompt in a list widget. A tap copies it, with a checkmark to confirm; a prompt with placeholders opens
/// the app to fill them in.
struct PromptWidgetRow: View {
    let item: WidgetPromptItem
    let isCopied: Bool

    var body: some View {
        PromptWidgetAction(item: item) {
            HStack {
                Image(systemName: isCopied ? "checkmark.circle.fill" : (item.isFavorite ? "star.fill" : "text.bubble"))
                    .foregroundStyle(isCopied ? AnyShapeStyle(.green) : AnyShapeStyle(.tint))
                    .contentTransition(.symbolEffect(.replace))
                Text(item.title)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if item.hasPlaceholders {
                    Image(systemName: "curlybraces")
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Mit Platzhaltern")
                }
            }
            .font(.subheadline)
        }
        .accessibilityLabel(accessibilityLabel)
    }

    private var accessibilityLabel: String {
        if isCopied { return "\(item.title), kopiert" }
        return item.hasPlaceholders ? "\(item.title) ausfüllen" : "\(item.title) kopieren"
    }
}
