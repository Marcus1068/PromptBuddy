//
//  TagColor.swift
//  PromptBuddy
//

import SwiftUI

/// The colors a tag can have.
nonisolated enum TagColor: String, CaseIterable, Identifiable, Sendable {
    case red, orange, yellow, green, mint, teal, blue, indigo, purple, pink, gray

    var id: Self { self }

    var color: Color {
        switch self {
        case .red: .red
        case .orange: .orange
        case .yellow: .yellow
        case .green: .green
        case .mint: .mint
        case .teal: .teal
        case .blue: .blue
        case .indigo: .indigo
        case .purple: .purple
        case .pink: .pink
        case .gray: .gray
        }
    }

    var displayName: String {
        switch self {
        case .red: String(localized: "Rot")
        case .orange: String(localized: "Orange")
        case .yellow: String(localized: "Gelb")
        case .green: String(localized: "Grün")
        case .mint: String(localized: "Mint")
        case .teal: String(localized: "Türkis")
        case .blue: String(localized: "Blau")
        case .indigo: String(localized: "Indigo")
        case .purple: String(localized: "Violett")
        case .pink: String(localized: "Pink")
        case .gray: String(localized: "Grau")
        }
    }

    /// A stable color for a tag name, so the same tag gets the same color on every device.
    static func suggested(for key: String) -> TagColor {
        let palette = allCases.filter { $0 != .gray }
        let sum = key.unicodeScalars.reduce(0) { $0 &+ Int($1.value) }
        return palette[sum % palette.count]
    }
}
