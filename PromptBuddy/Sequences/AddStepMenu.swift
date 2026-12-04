//
//  AddStepMenu.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Toolbar menu that adds a new or an existing prompt as the next step.
struct AddStepMenu: View {
    @Environment(LibraryModel.self) private var library
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif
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
                            let step = library.append(prompt, to: sequence)
                            if showsAddedStep {
                                library.selectedStep = step
                            }
                        }
                    }
                }
            }
        }
        .help("Schritt hinzufügen")
    }

    /// Whether an added step is selected, so its prompt opens beside the steps. On iPhone that would replace the
    /// sequence with the prompt after every step added, so the step only appears in the list there.
    private var showsAddedStep: Bool {
        #if os(iOS)
        horizontalSizeClass != .compact
        #else
        true
        #endif
    }

    private var sortedPrompts: [Prompt] {
        prompts.sorted { $0.displayTitle.localizedStandardCompare($1.displayTitle) == .orderedAscending }
    }
}
