//
//  PromptListEmptyText.swift
//  PromptBuddyWidgets
//

import SwiftUI

/// What the prompts widget says when it has no prompts to show.
struct PromptListEmptyText: View {
    let source: WidgetPromptSource
    let hasTag: Bool

    var body: some View {
        Group {
            switch source {
            case .favorites:
                Text("Markiere Prompts als Favorit, damit sie hier erscheinen.")
            case .recentlyUsed:
                Text("Kopierte Prompts erscheinen hier.")
            case .tag:
                if hasTag {
                    Text("Kein Prompt hat diesen Tag.")
                } else {
                    Text("Wähle in den Widget-Einstellungen einen Tag.")
                }
            }
        }
        .font(.caption)
        .foregroundStyle(.secondary)
    }
}
