//
//  SequenceRunnerToolbar.swift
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

/// The buttons of a running sequence: finish, go back, copy, and copy and go on.
///
/// On the Mac and on a wide iPad they sit in the toolbar. On iPhone, where the step list is hidden, they move to the
/// bottom bar and "Kopieren & weiter" shows its title, since it is the button used most.
struct SequenceRunnerToolbar: ToolbarContent {
    let runner: SequenceRunner
    /// Whether the sheet shows only the current step, as on iPhone.
    let isCompact: Bool
    let copy: () -> Void
    let finish: () -> Void

    var body: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Fertig", action: finish)
        }
        ToolbarItemGroup(placement: actionPlacement) {
            Button("Zurück", systemImage: "chevron.backward") {
                runner.goBack()
            }
            .disabled(!runner.canGoBack)

            Button("Kopieren", systemImage: "doc.on.doc", action: copy)

            if isCompact {
                Spacer()
            }

            SequenceRunnerNextButton(runner: runner, showsTitle: isCompact, copy: copy, finish: finish)
        }
    }

    private var actionPlacement: ToolbarItemPlacement {
        #if os(iOS)
        isCompact ? .bottomBar : .primaryAction
        #else
        .primaryAction
        #endif
    }
}
