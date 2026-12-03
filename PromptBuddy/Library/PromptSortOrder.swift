//
//  PromptSortOrder.swift
//  PromptBuddy
//

import Foundation

/// The ways the prompt list can be sorted.
nonisolated enum PromptSortOrder: String, CaseIterable, Identifiable, Sendable {
    case updated
    case created
    case title
    case lastUsed
    case useCount

    var id: Self { self }

    var displayName: String {
        switch self {
        case .updated: String(localized: "Zuletzt geändert")
        case .created: String(localized: "Erstellt am")
        case .title: String(localized: "Titel")
        case .lastUsed: String(localized: "Zuletzt verwendet")
        case .useCount: String(localized: "Häufigkeit")
        }
    }
}
