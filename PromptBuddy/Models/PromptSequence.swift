//
//  PromptSequence.swift
//  PromptBuddy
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
    /// The steps in the order they should be used.
    var orderedSteps: [SequenceStep] {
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
