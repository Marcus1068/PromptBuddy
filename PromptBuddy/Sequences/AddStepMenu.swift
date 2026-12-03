//
//  AddStepMenu.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Toolbar menu that adds a new or an existing prompt as the next step.
struct AddStepMenu: View {
    @Environment(LibraryModel.self) private var library
    @Query(sort: \Prompt.title) private var prompts: [Prompt]
    let sequence: PromptSequence

    var body: some View {
        Menu("Schritt hinzufügen", systemImage: "plus") {
            Button("Neuer Prompt", systemImage: "square.and.pencil") {
                library.createPrompt()
            }
            if !prompts.isEmpty {
                Divider()
                Section("Vorhandener Prompt") {
                    ForEach(sortedPrompts) { prompt in
                        Button(prompt.displayTitle) {
                            library.selectedStep = library.append(prompt, to: sequence)
                        }
                    }
                }
            }
        }
        .help("Schritt hinzufügen")
    }

    private var sortedPrompts: [Prompt] {
        prompts.sorted { $0.displayTitle.localizedStandardCompare($1.displayTitle) == .orderedAscending }
    }
}
