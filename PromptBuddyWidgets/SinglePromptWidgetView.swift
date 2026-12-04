//
//  SinglePromptWidgetView.swift
//  PromptBuddyWidgets
//

import SwiftUI
import WidgetKit

/// The single prompt widget: the whole widget copies the prompt, or opens the app to fill in its placeholders.
struct SinglePromptWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: SinglePromptEntry

    var body: some View {
        if let item = entry.item {
            PromptWidgetAction(item: item) {
                if isLockScreen {
                    SinglePromptLockScreenContent(item: item, isCopied: entry.isCopied)
                } else {
                    SinglePromptHomeContent(item: item, isCopied: entry.isCopied)
                }
            }
        } else {
            SinglePromptEmptyContent(isLockScreen: isLockScreen, isPromptDeleted: entry.isPromptDeleted)
        }
    }

    private var isLockScreen: Bool {
        #if os(iOS)
        family == .accessoryRectangular
        #else
        false
        #endif
    }
}

#Preview(as: .systemSmall) {
    SinglePromptWidget()
} timeline: {
    SinglePromptEntry.preview
    SinglePromptEntry(date: .now, item: SinglePromptEntry.preview.item, isCopied: true)
    SinglePromptEntry(date: .now, item: nil, isCopied: false, isPromptDeleted: true)
}
