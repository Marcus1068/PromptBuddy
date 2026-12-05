//
//  PromptSequence.swift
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

/// An ordered group of prompts that belong together and are used one after another.
///
/// CloudKit doesn't preserve the order of to-many relationships, so the order
/// is stored explicitly in `SequenceStep.position`.
@Model
final class PromptSequence {
    var name: String = ""
    var notes: String = ""
    var createdAt: Date = Date.now
    var updatedAt: Date = Date.now

    @Relationship(deleteRule: .cascade, inverse: \SequenceStep.sequence)
    var steps: [SequenceStep]? = []

    init(name: String, notes: String = "") {
        self.name = name
        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
    }
}

extension PromptSequence {
    /// The steps in the order they should be used. Steps whose prompt lies in the trash are left out; they come
    /// back when the prompt is restored.
    var orderedSteps: [SequenceStep] {
        allOrderedSteps.filter { $0.prompt?.isTrashed != true }
    }

    /// All steps in order, including those whose prompt lies in the trash. For numbering the positions.
    var allOrderedSteps: [SequenceStep] {
        (steps ?? []).sorted {
            if $0.position != $1.position { return $0.position < $1.position }
            return $0.createdAt < $1.createdAt
        }
    }

    /// The name to show in lists.
    var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? String(localized: "Unbenannter Ablauf") : trimmed
    }
}
