//
//  PrintDocument.swift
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

/// Something the user prints: a single prompt or a whole sequence with all its steps.
nonisolated enum PrintDocument: Equatable, Sendable {
    case prompt(PrintablePrompt)
    case sequence(name: String, notes: String, steps: [PrintableStep])

    /// The name of the print job, which is also the suggested file name when saving as PDF.
    var title: String {
        switch self {
        case .prompt(let prompt): prompt.title
        case .sequence(let name, _, _): name
        }
    }

    /// Whether the document has steps, which can each start on a new page.
    var hasSteps: Bool {
        if case .sequence = self { true } else { false }
    }
}

extension PrintDocument {
    /// A single stored prompt.
    @MainActor
    init(prompt: Prompt) {
        self = .prompt(PrintablePrompt(prompt))
    }

    /// A stored sequence with its steps in order.
    @MainActor
    init(sequence: PromptSequence) {
        let steps = sequence.orderedSteps.enumerated().map { index, step in
            PrintableStep(number: index + 1, note: step.note, prompt: step.prompt.map(PrintablePrompt.init))
        }
        self = .sequence(name: sequence.displayName, notes: sequence.notes, steps: steps)
    }
}
