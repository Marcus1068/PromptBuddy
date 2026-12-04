//
//  SequenceRunnerStepMenu.swift
//  PromptBuddy
//

import SwiftUI

/// Jumps to another step of a running sequence. Used on iPhone, where the step list is hidden.
struct SequenceRunnerStepMenu: View {
    let runner: SequenceRunner

    var body: some View {
        Menu("Schritte", systemImage: "list.number") {
            Picker("Schritt", selection: stepSelection) {
                ForEach(runner.steps) { step in
                    Label {
                        Text(verbatim: "\(step.id + 1). \(step.title)")
                    } icon: {
                        if runner.copiedIndices.contains(step.id) {
                            Image(systemName: "checkmark.circle")
                        }
                    }
                    .tag(step.id)
                }
            }
        }
    }

    private var stepSelection: Binding<Int> {
        Binding {
            runner.currentIndex
        } set: { index in
            runner.go(to: index)
        }
    }
}
