//
//  CopyPromptControlActionLabel.swift
//  PromptBuddyWidgets
//

import SwiftUI

/// What the "Prompt kopieren" control shows right after a tap.
struct CopyPromptControlActionLabel: View {
    let hasPlaceholders: Bool

    var body: some View {
        if hasPlaceholders {
            Label("Ausfüllen", systemImage: "curlybraces")
        } else {
            Label("Kopiert", systemImage: "checkmark")
        }
    }
}
