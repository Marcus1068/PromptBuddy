//
//  SinglePromptLockScreenContent.swift
//  PromptBuddyWidgets
//

import SwiftUI
import WidgetKit

/// The single prompt widget on the Lock Screen: title and what a tap does, in the system's tinted style.
struct SinglePromptLockScreenContent: View {
    let item: WidgetPromptItem
    let isCopied: Bool

    var body: some View {
        VStack(alignment: .leading) {
            Text(item.title)
                .font(.headline)
                .lineLimit(1)
                .widgetAccentable()
            Text(item.content)
                .font(.caption)
                .lineLimit(1)
            SinglePromptActionLabel(hasPlaceholders: item.hasPlaceholders, isCopied: isCopied)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
