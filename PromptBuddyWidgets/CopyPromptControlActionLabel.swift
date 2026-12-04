//
//  CopyPromptControlActionLabel.swift
//  PromptBuddyWidgets
//

import SwiftUI

/// What the "Prompt kopieren" control shows right after a tap.
struct CopyPromptControlActionLabel: View {
    let value: CopyPromptControlValue

    var body: some View {
        if !value.isConfigured {
            Label("Prompt wählen", systemImage: "doc.on.doc")
        } else if value.isDeleted {
            Label("Nicht gefunden", systemImage: "xmark")
        } else if value.hasPlaceholders {
            Label("Ausfüllen", systemImage: "curlybraces")
        } else {
            Label("Kopiert", systemImage: "checkmark")
        }
    }
}
