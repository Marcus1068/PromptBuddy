//
//  SequenceRunnerNextButton.swift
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
