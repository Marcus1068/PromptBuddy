//
//  AppTheme.swift
//  PromptBuddy
//

import SwiftUI

/// The color themes the user can choose in Settings.
nonisolated enum AppTheme: String, CaseIterable, Identifiable, Sendable {
    case system, aurora, ocean, sunset, forest, lavender, graphite

    var id: Self { self }

    var displayName: String {
        switch self {
        case .system: String(localized: "System")
        case .aurora: String(localized: "Polarlicht")
        case .ocean: String(localized: "Ozean")
        case .sunset: String(localized: "Abendrot")
        case .forest: String(localized: "Wald")
        case .lavender: String(localized: "Lavendel")
        case .graphite: String(localized: "Graphit")
        }
    }

    /// A short description shown in Settings.
    var summary: String {
        switch self {
        case .system: String(localized: "Folgt der Akzentfarbe von macOS")
        case .aurora: String(localized: "Türkis, Indigo und Magenta")
        case .ocean: String(localized: "Tiefes Blau und Lagune")
        case .sunset: String(localized: "Warmes Orange und Koralle")
        case .forest: String(localized: "Moos, Salbei und Petrol")
        case .lavender: String(localized: "Flieder und Rosa")
        case .graphite: String(localized: "Ruhige Grautöne")
        }
    }
}
