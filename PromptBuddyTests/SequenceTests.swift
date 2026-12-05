//
//  SequenceTests.swift
//  PromptBuddyTests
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

import Foundation
@testable import PromptBuddy
import SwiftData
import Testing

@MainActor
struct SequenceTests {
    private let container = PersistenceController.makeInMemoryContainer()
    private let library: LibraryModel

    init() {
        let defaults = UserDefaults(suiteName: "SequenceTests-\(UUID().uuidString)") ?? .standard
        library = LibraryModel(modelContext: container.mainContext, defaults: defaults)
    }

    // MARK: Ordering

    @Test(arguments: [
        (IndexSet([0]), 3, ["B", "C", "A"]),
        (IndexSet([2]), 0, ["C", "A", "B"]),
        (IndexSet([0, 1]), 3, ["C", "A", "B"]),
        (IndexSet([1]), 1, ["A", "B", "C"])
    ])
    func reordersLikeOnMove(source: IndexSet, destination: Int, expected: [String]) {
        #expect(SequenceOrdering.reordered(["A", "B", "C"], moving: source, to: destination) == expected)
    }

    // MARK: Library actions

    private func makeSequence(with titles: [String]) -> PromptSequence {
        let sequence = library.createSequence(named: "Test", select: false)
        for title in titles {
            let prompt = Prompt(title: title)
            library.modelContext.insert(prompt)
            library.append(prompt, to: sequence)
        }
        return sequence
    }

    @Test func renamingTrimsTheName() {
        let sequence = makeSequence(with: [])
        library.rename(sequence, to: "  Morgenroutine \n")
        #expect(sequence.name == "Morgenroutine")
    }

    @Test func renamingToAnEmptyNameKeepsTheOldOne() {
        let sequence = makeSequence(with: [])
        library.rename(sequence, to: "   ")
        #expect(sequence.name == "Test")
    }

    private func titles(of sequence: PromptSequence) -> [String] {
        sequence.orderedSteps.compactMap { $0.prompt?.title }
    }

    @Test func appendsStepsInOrder() {
        let sequence = makeSequence(with: ["Planen", "Umsetzen", "Prüfen"])
        #expect(titles(of: sequence) == ["Planen", "Umsetzen", "Prüfen"])
        #expect(sequence.orderedSteps.map(\.position) == [0, 1, 2])
    }

    @Test func movesSteps() {
        let sequence = makeSequence(with: ["Planen", "Umsetzen", "Prüfen"])
        library.moveSteps(in: sequence, from: IndexSet([2]), to: 0)
        #expect(titles(of: sequence) == ["Prüfen", "Planen", "Umsetzen"])
    }

    @Test func removingStepClosesGaps() throws {
        let sequence = makeSequence(with: ["Planen", "Umsetzen", "Prüfen"])
        let middle = try #require(sequence.orderedSteps.dropFirst().first)
        library.removeStep(middle)
        #expect(titles(of: sequence) == ["Planen", "Prüfen"])
        #expect(sequence.orderedSteps.map(\.position) == [0, 1])
    }

    @Test func deletingPromptRemovesItFromSequences() throws {
        let sequence = makeSequence(with: ["Planen", "Umsetzen"])
        let prompt = try #require(sequence.orderedSteps.first?.prompt)
        library.delete(prompt)
        #expect(titles(of: sequence) == ["Umsetzen"])
    }

    @Test func newPromptInSequenceViewBecomesLastStep() {
        let sequence = makeSequence(with: ["Planen"])
        library.sidebarSelection = .sequence(sequence.persistentModelID)
        let prompt = library.createPrompt(title: "Neu")
        #expect(sequence.orderedSteps.last?.prompt == prompt)
        #expect(library.detailPrompt == prompt)
    }

    // MARK: Runner

    @Test func runnerSharesPlaceholderValuesAcrossSteps() {
        let runner = SequenceRunner(steps: [
            .init(id: 0, title: "Eins", content: "Plane {{Projekt}}"),
            .init(id: 1, title: "Zwei", content: "Teste {{Projekt}} mit {{Tool}}")
        ])
        #expect(runner.allPlaceholders.map(\.name) == ["Projekt", "Tool"])

        runner.values["Projekt"] = "PromptBuddy"
        #expect(runner.copyCurrentStep() == "Plane PromptBuddy")
        #expect(!runner.isLastStep)

        runner.advance()
        #expect(runner.currentPlaceholders.map(\.name) == ["Projekt", "Tool"])
        #expect(runner.renderedCurrentStep == "Teste PromptBuddy mit {{Tool}}")
        #expect(runner.isLastStep)

        runner.advance()
        #expect(runner.currentIndex == 1)
        _ = runner.copyCurrentStep()
        #expect(runner.isComplete)
    }

    @Test func runnerNavigationStaysInBounds() {
        let runner = SequenceRunner(steps: [.init(id: 0, title: "Eins", content: "A")])
        runner.goBack()
        runner.go(to: 5)
        #expect(runner.currentIndex == 0)
        #expect(!runner.canGoBack)
    }
}
