//
//  TagSidebarRow.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// A tag in the sidebar, in its color and with its number of prompts.
struct TagSidebarRow: View {
    let tag: PromptTag

    var body: some View {
        Label {
            Text(tag.name)
        } icon: {
            Image(systemName: "tag.fill")
                .foregroundStyle(tag.color.color)
        }
        .badge(tag.promptCount)
    }
}
