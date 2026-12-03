//
//  AppearanceMode.swift
//  PromptBuddy
//

import SwiftUI

/// Light, dark or the system setting.
nonisolated enum AppearanceMode: String, CaseIterable, Identifiable, Sendable {
    case system, light, dark

    var id: Self { self }

    var displayName: String {
        switch self {
        case .system: String(localized: "Automatisch")
        case .light: String(localized: "Hell")
        case .dark: String(localized: "Dunkel")
        }
    }

    var systemImage: String {
        switch self {
        case .system: "circle.lefthalf.filled"
        case .light: "sun.max"
        case .dark: "moon"
        }
    }

    /// The color scheme to force, or `nil` to follow the system.
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
