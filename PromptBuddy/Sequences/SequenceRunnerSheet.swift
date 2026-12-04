//
//  SequenceRunnerSheet.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Goes through a sequence step by step: fill in placeholders, copy, next.
struct SequenceRunnerSheet: View {
    @Environment(LibraryModel.self) private var library
    @Environment(\.dismiss) private var dismiss
    let sequence: PromptSequence
    @State private var runner: SequenceRunner
    private let prompts: [Prompt?]

    init(sequence: PromptSequence) {
        self.sequence = sequence
        let steps = sequence.orderedSteps
        self.prompts = steps.map(\.prompt)
        let snapshots = steps.enumerated().map { index, step in
            SequenceRunner.Step(
                id: index,
                title: step.prompt?.displayTitle ?? String(localized: "Gelöschter Prompt"),
                content: step.prompt?.content ?? ""
            )
        }
        _runner = State(initialValue: SequenceRunner(steps: snapshots))
    }

    var body: some View {
        NavigationSplitView {
            List(selection: stepSelection) {
                ForEach(runner.steps) { step in
                    Label {
                        Text(step.title)
                            .lineLimit(2)
                    } icon: {
                        StepNumberIcon(number: step.id + 1, isDone: runner.copiedIndices.contains(step.id))
                    }
                    .tag(step.id)
                }
            }
            .navigationSplitViewColumnWidth(min: 200, ideal: 240)
        } detail: {
            SequenceRunnerStepView(runner: runner)
        }
        .navigationTitle(sequence.displayName)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Fertig") {
                    dismiss()
                }
            }
            ToolbarItemGroup(placement: .primaryAction) {
                Button("Zurück", systemImage: "chevron.backward") {
                    runner.goBack()
                }
                .disabled(!runner.canGoBack)

                Button("Kopieren", systemImage: "doc.on.doc") {
                    copyCurrentStep()
                }

                Button(
                    runner.isLastStep
                        ? String(localized: "Kopieren & beenden")
                        : String(localized: "Kopieren & weiter"),
                    systemImage: "arrow.forward.circle.fill"
                ) {
                    copyCurrentStep()
                    if runner.isLastStep {
                        dismiss()
                    } else {
                        runner.advance()
                    }
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .macMinimumSize(width: 760, height: 500)
        .onAppear {
            runner.values = library.rememberedPlaceholderValues(for: runner.allPlaceholders)
        }
    }

    private var stepSelection: Binding<Int?> {
        Binding {
            runner.currentIndex
        } set: { index in
            if let index { runner.go(to: index) }
        }
    }

    private func copyCurrentStep() {
        guard let text = runner.copyCurrentStep() else { return }
        Clipboard.copy(text)
        library.rememberPlaceholderValues(runner.values)
        if prompts.indices.contains(runner.currentIndex), let prompt = prompts[runner.currentIndex] {
            prompt.markUsed()
            library.save()
        }
    }
}
