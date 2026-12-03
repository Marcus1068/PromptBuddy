//
//  SequenceSidebarRow.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// A sequence in the sidebar, with its number of steps.
struct SequenceSidebarRow: View {
    let sequence: PromptSequence

    var body: some View {
        Label {
            Text(sequence.displayName)
        } icon: {
            Image(systemName: "list.number")
                .foregroundStyle(.tint)
        }
            .badge(sequence.steps?.count ?? 0)
    }
}
