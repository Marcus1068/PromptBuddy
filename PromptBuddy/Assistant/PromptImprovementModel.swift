//
//  PromptImprovementModel.swift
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

/// Asks the writing help for a better wording of a prompt and prepares the comparison with the original.
@MainActor
@Observable
final class PromptImprovementModel {
    enum State: Equatable {
        case loading
        case ready(PromptImprovement)
        case failed(String)
    }

    /// The text when the window opened. The suggestion is compared with this.
    let original: String
    let format: PromptFormat
    private(set) var state = State.loading
    private let assistant: any PromptAssisting

    init(original: String, format: PromptFormat, assistant: any PromptAssisting) {
        self.original = original
        self.format = format
        self.assistant = assistant
    }

    /// The suggestion, once there is one.
    var improvement: PromptImprovement? {
        if case .ready(let improvement) = state { improvement } else { nil }
    }

    /// Placeholders and snippets of the original that the suggestion lost.
    var missingReferences: [String] {
        improvement.map { PromptReferenceCheck.missingReferences(in: $0.text, comparedTo: original) } ?? []
    }

    /// The comparison, line by line: red only in the original, green only in the suggestion.
    var diffLines: [DiffLine] {
        improvement.map { TextDiff.lines(from: original, to: $0.text) } ?? []
    }

    /// Whether the suggestion differs from the original.
    var hasChanges: Bool {
        guard let improvement else { return false }
        return improvement.text != original.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Asks for a suggestion. Asking again replaces the previous one.
    func generate() async {
        state = .loading
        do {
            state = .ready(try await assistant.improve(original, format: format))
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
