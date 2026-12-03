//
//  PreviewSampleData.swift
//  PromptBuddy
//

import SwiftData

/// Sample prompts for Xcode previews.
enum PreviewSampleData {
    static func makeContainer() -> ModelContainer {
        let container = PersistenceController.makeInMemoryContainer()
        let context = container.mainContext
        let store = TagStore(modelContext: context)

        let review = Prompt(
            title: "Code Review",
            content: """
            # Code Review
            Prüfe den folgenden **{{Sprache}}**-Code auf:
            - Fehler
            - Lesbarkeit
            - `async`/`await`-Probleme
            """
        )
        let summary = Prompt(
            title: "Zusammenfassung",
            content: "Fasse den Text in {{Anzahl}} Stichpunkten zusammen.",
            format: .plainText
        )
        let plan = Prompt(title: "Projektplan", content: "Erstelle einen Plan für {{Projekt}}.")
        review.isFavorite = true

        for prompt in [review, summary, plan] {
            context.insert(prompt)
        }
        if let swift = store.tag(named: "Swift"), let writing = store.tag(named: "Schreiben") {
            store.add(swift, to: review)
            store.add(writing, to: summary)
        }

        let sequence = PromptSequence(name: "Feature umsetzen")
        context.insert(sequence)
        for (index, prompt) in [plan, review].enumerated() {
            let step = SequenceStep(position: index)
            context.insert(step)
            step.prompt = prompt
            step.sequence = sequence
        }
        return container
    }
}
