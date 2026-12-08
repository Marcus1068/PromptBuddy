//
//  SequenceRunner.swift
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

/// Steps through a sequence: shows one prompt at a time, fills its placeholders and copies it.
///
/// Placeholder values are shared by all steps, so `{{Projekt}}` only has to be entered once per run.
@MainActor
@Observable
final class SequenceRunner {
    /// A snapshot of one step, so the run isn't affected by edits made at the same time.
    struct Step: Identifiable, Equatable {
        let id: Int
        let title: String
        let content: String
        /// Source code is copied exactly as written: its `{{…}}` aren't placeholders.
        var isLiteral = false

        /// The text with placeholder syntax, or an empty string for source code, which has none.
        fileprivate var placeholderText: String {
            isLiteral ? "" : content
        }
    }

    let steps: [Step]
    private(set) var currentIndex = 0
    private(set) var copiedIndices: Set<Int> = []
    var values: [String: String]

    init(steps: [Step], initialValues: [String: String] = [:]) {
        self.steps = steps
        self.values = initialValues
    }

    var currentStep: Step? {
        steps.indices.contains(currentIndex) ? steps[currentIndex] : nil
    }

    /// Placeholders in the current step, with their default values and options.
    var currentPlaceholders: [PlaceholderDefinition] {
        currentStep.map { PlaceholderParser.definitions(in: $0.placeholderText) } ?? []
    }

    /// All placeholders across the run, in order of first appearance. A default value or options declared in any
    /// step count for the whole run.
    var allPlaceholders: [PlaceholderDefinition] {
        PlaceholderParser.definitions(in: steps.map(\.placeholderText).joined(separator: "\n"))
    }

    /// Sets the values the run starts with: default values and options, otherwise remembered ones.
    func applyInitialValues(remembered: [String: String]) {
        values = PlaceholderDefinition.initialValues(for: allPlaceholders, remembered: remembered)
    }

    /// The current step split into plain text and placeholders, for the preview.
    var currentSegments: [PlaceholderSegment] {
        currentStep.map { step in
            step.isLiteral ? [.text(step.content)] : PlaceholderParser.segments(of: step.content)
        } ?? []
    }

    /// The current step's text with placeholders filled in.
    var renderedCurrentStep: String {
        currentStep.map { step in
            step.isLiteral ? step.content : PlaceholderParser.fill(step.content, with: values)
        } ?? ""
    }

    var isLastStep: Bool { currentIndex >= steps.count - 1 }
    var canGoBack: Bool { currentIndex > 0 }
    var isComplete: Bool { !steps.isEmpty && copiedIndices.count == steps.count }

    /// Marks the current step as copied and returns its filled-in text.
    func copyCurrentStep() -> String? {
        guard currentStep != nil else { return nil }
        copiedIndices.insert(currentIndex)
        return renderedCurrentStep
    }

    func advance() {
        guard !isLastStep else { return }
        currentIndex += 1
    }

    func goBack() {
        guard canGoBack else { return }
        currentIndex -= 1
    }

    func go(to index: Int) {
        guard steps.indices.contains(index) else { return }
        currentIndex = index
    }
}
