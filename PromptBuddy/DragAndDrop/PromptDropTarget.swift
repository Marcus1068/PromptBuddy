//
//  PromptDropTarget.swift
//  PromptBuddy
//

import Foundation

/// A sidebar entry that prompts can be dropped on.
enum PromptDropTarget {
    /// Marks the prompts as favorites.
    case favorites
    /// Adds the prompts as the last steps of the sequence.
    case sequence(PromptSequence)
    /// Gives the prompts the tag.
    case tag(PromptTag)
}
