//
//  SequenceRunnerSheet.swift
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

import SwiftData
import SwiftUI

/// Goes through a sequence step by step: fill in placeholders, copy, next.
///
/// The Mac and a wide iPad list the steps beside the current one. On iPhone a split view would collapse and hide its
/// toolbar, so the sheet shows only the current step there, with a menu to jump to another step.
struct SequenceRunnerSheet: View {
    @Environment(LibraryModel.self) private var library
    @Environment(\.dismiss) private var dismiss
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif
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
                content: step.prompt?.expandedContent ?? "",
                isLiteral: step.prompt?.format.isCode ?? false
            )
        }
        _runner = State(initialValue: SequenceRunner(steps: snapshots))
    }

    var body: some View {
        Group {
            if isCompact {
                NavigationStack {
                    SequenceRunnerStepView(runner: runner)
                        .navigationTitle(sequence.displayName)
                        .toolbarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .primaryAction) {
                                SequenceRunnerStepMenu(runner: runner)
                            }
                            SequenceRunnerToolbar(runner: runner, isCompact: true, copy: copyCurrentStep) {
                                dismiss()
                            }
                        }
                }
            } else {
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
                    SequenceRunnerToolbar(runner: runner, isCompact: false, copy: copyCurrentStep) {
                        dismiss()
                    }
                }
            }
        }
        .macMinimumSize(width: 760, height: 500)
        .onAppear {
            runner.applyInitialValues(
                remembered: library.rememberedPlaceholderValues(for: runner.allPlaceholders.map(\.name))
            )
        }
    }

    /// Whether the sheet is too narrow for the step list, as on iPhone.
    private var isCompact: Bool {
        #if os(iOS)
        horizontalSizeClass == .compact
        #else
        false
        #endif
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
