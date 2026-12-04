//
//  PlaceholderFillModel.swift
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
