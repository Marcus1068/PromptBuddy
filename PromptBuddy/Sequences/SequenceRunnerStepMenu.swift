//
//  SequenceRunnerStepMenu.swift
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
