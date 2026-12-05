//
//  SequenceRunnerStepView.swift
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
                        PlaceholderFormView(definitions: runner.currentPlaceholders, values: $runner.values)
                    }
                }

                Section("Text") {
                    PlaceholderPreviewText(segments: runner.currentSegments, values: runner.values)
                }
            }
            .formStyle(.grouped)
        } else {
            ContentUnavailableView("Keine Schritte", systemImage: "list.number")
        }
    }
}
