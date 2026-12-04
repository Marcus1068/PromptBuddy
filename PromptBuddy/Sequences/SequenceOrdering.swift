//
//  SequenceOrdering.swift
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
