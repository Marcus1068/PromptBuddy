//
//  PlaceholderFocus.swift
//  PromptBuddy
//

import Foundation

/// Where the focus goes when Return is pressed in a placeholder field.
nonisolated enum PlaceholderFocus {
    /// The placeholder after `name`, or `nil` after the last one, which hides the keyboard.
    static func name(after name: String, in names: [String]) -> String? {
        guard let index = names.firstIndex(of: name), names.indices.contains(index + 1) else { return nil }
        return names[index + 1]
    }
}
