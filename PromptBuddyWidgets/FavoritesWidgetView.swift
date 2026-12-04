//
//  FavoritesWidgetView.swift
//  PromptBuddyWidgets
//

import SwiftUI
import WidgetKit

/// The list of prompts in the favorites widget. Its length depends on the widget size.
struct FavoritesWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: FavoritesEntry

    var body: some View {
        VStack(alignment: .leading) {
            Label("PromptBuddy", systemImage: "text.bubble")
                .font(.caption)
                .bold()
                .foregroundStyle(.tint)

            if entry.items.isEmpty {
                Text("Markiere Prompts als Favorit, damit sie hier erscheinen.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
            } else {
                ForEach(entry.items.prefix(maximumCount)) { item in
                    PromptWidgetRow(item: item, isCopied: item.id == entry.copiedPromptID)
                }
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var maximumCount: Int {
        switch family {
        case .systemSmall: 3
        case .systemLarge: 8
        default: 4
        }
    }
}

#Preview(as: .systemMedium) {
    FavoritesWidget()
} timeline: {
    FavoritesEntry.preview
}
