//
//  SequenceStep.swift
//  PromptBuddy
//

import Foundation
import SwiftData

/// One position in a `PromptSequence`. A prompt can appear in several sequences, and more than once in the same one.
@Model
final class SequenceStep {
    var position: Int = 0
    var note: String = ""
    var createdAt: Date = Date.now
    var prompt: Prompt?
    var sequence: PromptSequence?

    init(position: Int) {
        self.position = position
        self.createdAt = .now
    }
}
