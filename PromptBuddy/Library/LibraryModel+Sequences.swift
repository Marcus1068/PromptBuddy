//
//  LibraryModel+Sequences.swift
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

import Foundation
import SwiftData

/// Actions for ordered groups of prompts.
extension LibraryModel {
    @discardableResult
    func createSequence(named name: String = String(localized: "Neuer Ablauf"), select: Bool = true) -> PromptSequence {
        let sequence = PromptSequence(name: name)
        modelContext.insert(sequence)
        save()
        if select {
            sidebarSelection = .sequence(sequence.persistentModelID)
        }
        return sequence
    }

    /// Adds a prompt as the last step of a sequence.
    @discardableResult
    func append(_ prompt: Prompt, to sequence: PromptSequence) -> SequenceStep {
        let nextPosition = (sequence.allOrderedSteps.last?.position ?? -1) + 1
        let step = SequenceStep(position: nextPosition)
        modelContext.insert(step)
        step.prompt = prompt
        step.sequence = sequence
        sequence.updatedAt = .now
        save()
        return step
    }

    func moveSteps(in sequence: PromptSequence, from source: IndexSet, to destination: Int) {
        let visible = sequence.orderedSteps
        let reordered = SequenceOrdering.reordered(visible, moving: source, to: destination)
        // Steps hidden because their prompt is in the trash keep their place between the others.
        var allSteps = sequence.allOrderedSteps
        let visibleSlots = allSteps.indices.filter { visible.contains(allSteps[$0]) }
        for (slot, step) in zip(visibleSlots, reordered) {
            allSteps[slot] = step
        }
        for (index, step) in allSteps.enumerated() {
            step.position = index
        }
        sequence.updatedAt = .now
        save()
    }

    func removeStep(_ step: SequenceStep) {
        let sequence = step.sequence
        if selectedStep == step { selectedStep = nil }
        modelContext.delete(step)
        if let sequence {
            renumber(sequence, excluding: step)
        }
        save()
    }

    /// Gives a sequence a new name. An empty name is ignored, so a sequence can't lose its name by accident.
    func rename(_ sequence: PromptSequence, to name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed != sequence.name else { return }
        sequence.name = trimmed
        sequence.updatedAt = .now
        save()
    }

    func delete(_ sequence: PromptSequence) {
        if sidebarSelection == .sequence(sequence.persistentModelID) {
            sidebarSelection = .all
        }
        if runningSequence == sequence { runningSequence = nil }
        modelContext.delete(sequence)
        save()
    }

    /// Shows a sequence in the list column and selects one of its steps.
    func reveal(_ sequence: PromptSequence, stepNumber: Int) {
        sidebarSelection = .sequence(sequence.persistentModelID)
        let steps = sequence.orderedSteps
        if steps.indices.contains(stepNumber - 1) {
            selectedStep = steps[stepNumber - 1]
        }
    }

    func sequence(with id: PersistentIdentifier) -> PromptSequence? {
        var descriptor = FetchDescriptor<PromptSequence>(predicate: #Predicate { $0.persistentModelID == id })
        descriptor.fetchLimit = 1
        return try? modelContext.fetch(descriptor).first
    }

    /// Closes gaps in the step positions after a step was removed.
    func renumber(_ sequence: PromptSequence, excluding removedStep: SequenceStep? = nil) {
        let steps = sequence.allOrderedSteps.filter { $0 != removedStep && !$0.isDeleted }
        for (index, step) in steps.enumerated() {
            step.position = index
        }
    }
}
