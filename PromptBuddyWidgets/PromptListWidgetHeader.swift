//
//  PromptListWidgetHeader.swift
//  PromptBuddyWidgets
//

import SwiftUI

/// The title of the prompts widget: which prompts it shows.
struct PromptListWidgetHeader: View {
    let source: WidgetPromptSource
    let tagName: String?

    var body: some View {
        Group {
            switch source {
            case .favorites:
                Label("Favoriten", systemImage: "star")
            case .recentlyUsed:
                Label("Zuletzt verwendet", systemImage: "clock")
            case .tag:
                if let tagName {
                    Label(tagName, systemImage: "tag")
                } else {
                    Label("Tag", systemImage: "tag")
                }
            }
        }
        .font(.caption)
        .bold()
        .lineLimit(1)
        .foregroundStyle(.tint)
    }
}
