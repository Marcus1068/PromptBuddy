//
//  PromptWidgetRow.swift
//  PromptBuddyWidgets
//

import AppIntents
import SwiftUI
import WidgetKit

/// One prompt in a widget. A tap copies it; a checkmark confirms the copy.
struct PromptWidgetRow: View {
    let item: WidgetPromptItem
    let isCopied: Bool

    var body: some View {
        Button(intent: CopyPromptIntent(promptID: item.id)) {
            HStack {
                Image(systemName: isCopied ? "checkmark.circle.fill" : (item.isFavorite ? "star.fill" : "clock"))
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
        .buttonStyle(.plain)
        .accessibilityLabel(isCopied ? "\(item.title), kopiert" : "\(item.title) kopieren")
    }
}
