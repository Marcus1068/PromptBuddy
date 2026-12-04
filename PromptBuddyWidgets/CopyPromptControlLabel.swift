//
//  CopyPromptControlLabel.swift
//  PromptBuddyWidgets
//

import SwiftUI

/// The title and symbol of the "Prompt kopieren" control.
struct CopyPromptControlLabel: View {
    let value: CopyPromptControlValue

    var body: some View {
        if value.isConfigured {
            Label(value.title, systemImage: value.systemImage)
        } else {
            Label("Prompt wählen", systemImage: "doc.on.doc")
        }
    }
}
