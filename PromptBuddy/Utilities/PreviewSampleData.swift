//
//  PreviewSampleData.swift
//  PromptBuddy
//
//  Copyright (C) 2026 Marcus Deuß
//  SPDX-License-Identifier: GPL-3.0-or-later
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.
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
