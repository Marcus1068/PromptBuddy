//
//  PlaceholderFillButtons.swift
//  PromptBuddy
//

import SwiftUI

/// Cancel, copy and share in the fill-in dialog.
struct PlaceholderFillButtons: View {
    let hasShared: Bool
    let prefersSharing: Bool
    let shareText: String
    let shareSubject: String
    let onCancel: () -> Void
    let onCopy: () -> Void
    let onShared: (String?) -> Void

    var body: some View {
        Button(
            hasShared ? String(localized: "Fertig") : String(localized: "Abbrechen"),
            role: .cancel,
            action: onCancel
        )
        .keyboardShortcut(.cancelAction)

        FillActionButton(title: "Kopieren", systemImage: "doc.on.doc", isPrimary: !prefersSharing, action: onCopy)
            .keyboardShortcut(.return, modifiers: .command)
            .platformHelp(mac: "Ausgefüllten Prompt kopieren (⌘↩)", iOS: "Ausgefüllten Prompt kopieren")

        FillShareButton(isPrimary: prefersSharing, text: shareText, subject: shareSubject, onShared: onShared)
            .keyboardShortcut(.return, modifiers: [.command, .shift])
            .platformHelp(
                mac: "Ausgefüllten Prompt per Mail, Nachrichten oder AirDrop teilen (⇧⌘↩)",
                iOS: "Ausgefüllten Prompt per Mail, Nachrichten oder AirDrop teilen"
            )
    }
}
