//
//  SequenceRunnerNextButton.swift
//  PromptBuddy
//

import SwiftUI

/// Copies the current step of a running sequence and goes on to the next one, or finishes after the last step.
struct SequenceRunnerNextButton: View {
    let runner: SequenceRunner
    /// Whether to show the title beside the icon, as in the iPhone's bottom bar.
    let showsTitle: Bool
    let copy: () -> Void
    let finish: () -> Void

    var body: some View {
        if showsTitle {
            button
                .labelStyle(.titleAndIcon)
        } else {
            button
        }
    }

    private var button: some View {
        Button(title, systemImage: "arrow.forward.circle.fill", action: copyAndGoOn)
            .keyboardShortcut(.defaultAction)
    }

    private var title: String {
        runner.isLastStep
            ? String(localized: "Kopieren & beenden")
            : String(localized: "Kopieren & weiter")
    }

    private func copyAndGoOn() {
        copy()
        if runner.isLastStep {
            finish()
        } else {
            runner.advance()
        }
    }
}
