//
//  LibraryContentView.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// The middle column: the steps of a sequence or the filtered prompt list.
struct LibraryContentView: View {
    @Environment(LibraryModel.self) private var library
    @Query private var sequences: [PromptSequence]

    var body: some View {
        if case .sequence(let id) = library.sidebarSelection,
           let sequence = sequences.first(where: { $0.persistentModelID == id }) {
            SequenceDetailView(sequence: sequence)
        } else {
            PromptListView()
        }
    }
}
