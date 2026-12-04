//
//  SequenceRunner.swift
//  PromptBuddy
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

    /// Placeholders in the current step.
    var currentPlaceholders: [String] {
        currentStep.map { PlaceholderParser.placeholders(in: $0.content) } ?? []
    }

    /// All placeholders across the run, in order of first appearance.
    var allPlaceholders: [String] {
        var seen = Set<String>()
        return steps
            .flatMap { PlaceholderParser.placeholders(in: $0.content) }
            .filter { seen.insert($0).inserted }
    }

    /// The current step split into plain text and placeholders, for the preview.
    var currentSegments: [PlaceholderSegment] {
        currentStep.map { PlaceholderParser.segments(of: $0.content) } ?? []
    }

    /// The current step's text with placeholders filled in.
    var renderedCurrentStep: String {
        currentStep.map { PlaceholderParser.fill($0.content, with: values) } ?? ""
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
