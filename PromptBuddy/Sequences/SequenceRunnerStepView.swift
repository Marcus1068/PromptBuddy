//
//  SequenceRunnerStepView.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// The current step of a running sequence: placeholder fields and the filled-in text.
struct SequenceRunnerStepView: View {
    @Bindable var runner: SequenceRunner

    var body: some View {
        if let step = runner.currentStep {
            Form {
                Section {
                    LabeledContent("Schritt \(runner.currentIndex + 1) von \(runner.steps.count)") {
                        Text(step.title)
                            .bold()
                    }
                }

                if !runner.currentPlaceholders.isEmpty {
                    Section("Platzhalter") {
                        PlaceholderFormView(names: runner.currentPlaceholders, values: $runner.values)
                    }
                }

                Section("Text") {
                    Text(runner.renderedCurrentStep)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .formStyle(.grouped)
        } else {
            ContentUnavailableView("Keine Schritte", systemImage: "list.number")
        }
    }
}
