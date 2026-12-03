//
//  AddToSequenceMenu.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Menu that adds a prompt as the last step of an existing or new sequence.
struct AddToSequenceMenu: View {
    @Environment(LibraryModel.self) private var library
    @Query(sort: \PromptSequence.name) private var sequences: [PromptSequence]
    let prompt: Prompt

    var body: some View {
        Menu("Zu Ablauf hinzufügen", systemImage: "list.number") {
            ForEach(sequences) { sequence in
                Button(sequence.displayName) {
                    library.append(prompt, to: sequence)
                }
            }
            if !sequences.isEmpty {
                Divider()
            }
            Button("Neuer Ablauf mit diesem Prompt") {
                let sequence = library.createSequence(select: false)
                library.append(prompt, to: sequence)
            }
        }
    }
}
