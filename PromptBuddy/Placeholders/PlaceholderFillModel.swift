//
//  PlaceholderFillModel.swift
//  PromptBuddy
//

import Foundation
import Observation

/// The state of the fill-in dialog: entered values, progress and the filled-in text.
@MainActor
@Observable
final class PlaceholderFillModel {
    let text: String
    let names: [String]
    /// The text split into plain parts and placeholders, for the preview.
    let segments: [PlaceholderSegment]
    var values: [String: String]
    var remembersValues = true

    init(
        text: String,
        values: [String: String] = [:],
        recognizesAngleBrackets: Bool = PlaceholderSettings.recognizesAngleBrackets
    ) {
        self.text = text
        self.names = PlaceholderParser.placeholders(in: text, recognizesAngleBrackets: recognizesAngleBrackets)
        self.segments = PlaceholderParser.segments(of: text, recognizesAngleBrackets: recognizesAngleBrackets)
        self.values = values
    }

    /// The entered value for a placeholder, without surrounding whitespace.
    func value(for name: String) -> String {
        values[name, default: ""].trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var filledCount: Int {
        names.count { !value(for: $0).isEmpty }
    }

    var isComplete: Bool {
        filledCount == names.count
    }

    /// Placeholders that look like web addresses but don't contain a valid one.
    var namesWithInvalidURL: [String] {
        names.filter { PlaceholderKind(name: $0) == .url && !PlaceholderKind.isValidURL(value(for: $0)) }
    }

    /// The text with every filled-in placeholder replaced. Empty placeholders stay as they are.
    var filledText: String {
        segments.map { segment in
            switch segment {
            case .text(let string):
                string
            case .placeholder(let name, let original):
                value(for: name).isEmpty ? original : value(for: name)
            }
        }
        .joined()
    }
}
