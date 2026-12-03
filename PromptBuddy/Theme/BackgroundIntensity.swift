//
//  BackgroundIntensity.swift
//  PromptBuddy
//

import Foundation

/// How strongly the theme colors show through the window background.
nonisolated enum BackgroundIntensity: String, CaseIterable, Identifiable, Sendable {
    case off, subtle, vivid

    var id: Self { self }

    var displayName: String {
        switch self {
        case .off: String(localized: "Aus")
        case .subtle: String(localized: "Dezent")
        case .vivid: String(localized: "Kräftig")
        }
    }

    /// Opacity of the theme colors over the window background.
    var opacity: Double {
        switch self {
        case .off: 0
        case .subtle: 0.12
        case .vivid: 0.26
        }
    }
}
