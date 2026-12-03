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
        Label(sequence.displayName, systemImage: "list.number")
            .badge(sequence.steps?.count ?? 0)
    }
}
