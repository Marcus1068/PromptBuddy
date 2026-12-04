//
//  SinglePromptHomeContent.swift
//  PromptBuddyWidgets
//

import SwiftUI

/// The single prompt widget on the Home Screen or desktop: title, start of the text and what a tap does.
struct SinglePromptHomeContent: View {
    let item: WidgetPromptItem
    let isCopied: Bool

    var body: some View {
        VStack(alignment: .leading) {
            Image(systemName: item.hasPlaceholders ? "curlybraces" : "text.bubble")
                .foregroundStyle(.tint)
            Text(item.title)
                .font(.headline)
                .lineLimit(2)
            Text(item.content)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(3)
            Spacer(minLength: 0)
            SinglePromptActionLabel(hasPlaceholders: item.hasPlaceholders, isCopied: isCopied)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
