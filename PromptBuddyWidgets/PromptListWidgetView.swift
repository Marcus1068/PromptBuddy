//
//  PromptListWidgetView.swift
//  PromptBuddyWidgets
//

import SwiftUI
import WidgetKit

/// The list of prompts in the prompts widget. Its length depends on the widget size.
struct PromptListWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PromptListEntry

    var body: some View {
        VStack(alignment: .leading) {
            PromptListWidgetHeader(source: entry.source, tagName: entry.tagName)

            if entry.items.isEmpty {
                PromptListEmptyText(source: entry.source, hasTag: entry.tagName != nil)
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
    PromptListWidget()
} timeline: {
    PromptListEntry.preview
}
