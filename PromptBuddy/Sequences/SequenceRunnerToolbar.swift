//
//  SequenceRunnerToolbar.swift
//  PromptBuddy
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
