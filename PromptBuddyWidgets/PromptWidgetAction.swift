//
//  PromptWidgetAction.swift
//  PromptBuddyWidgets
//

import AppIntents
import SwiftUI
import WidgetKit

/// What a tap on a prompt in a widget does: copy it right away, or open the app to fill in its placeholders,
/// which a widget can't ask for. Both are buttons, because small widgets don't support links.
struct PromptWidgetAction<Label: View>: View {
    let item: WidgetPromptItem
    @ViewBuilder let label: Label

    var body: some View {
        if item.hasPlaceholders {
            Button(intent: FillPromptIntent(promptID: item.id)) {
                label
            }
            .buttonStyle(.plain)
        } else {
            Button(intent: CopyPromptIntent(promptID: item.id)) {
                label
            }
            .buttonStyle(.plain)
        }
    }
}
