//
//  SequenceOrdering.swift
//  PromptBuddy
//

import Foundation

/// Reordering for list moves, independent of SwiftUI so it can be tested.
nonisolated enum SequenceOrdering {
    /// Moves the elements at `source` so they're inserted before the element originally at `destination`.
    /// Same semantics as `onMove` in SwiftUI.
    static func reordered<Element>(_ elements: [Element], moving source: IndexSet, to destination: Int) -> [Element] {
        let moving = source.compactMap { elements.indices.contains($0) ? elements[$0] : nil }
        var remaining = elements.enumerated()
            .filter { !source.contains($0.offset) }
            .map(\.element)
        let removedBeforeDestination = source.count { $0 < destination }
        let insertionIndex = min(max(destination - removedBeforeDestination, 0), remaining.count)
        remaining.insert(contentsOf: moving, at: insertionIndex)
        return remaining
    }
}
