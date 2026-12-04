//
//  WidgetUsageEvent.swift
//  PromptBuddy
//

import Foundation

/// A copy made in a widget, which the app counts as a use the next time it becomes active.
nonisolated struct WidgetUsageEvent: Codable, Hashable, Sendable {
    /// The prompt's `uuid`.
    let promptID: String
    let date: Date
}
