//
//  PlaceholderFillBar.swift
//  PromptBuddy
//

import SwiftUI

/// The bottom bar of the fill-in dialog: status, cancel, copy and share.
struct PlaceholderFillBar: View {
    let status: String
    let isWarning: Bool
    let hasShared: Bool
    /// Makes "Share" the highlighted button when the dialog was opened for sharing.
    let prefersSharing: Bool
    let sharingPresenter: SharingPickerPresenter
    let onCancel: () -> Void
    let onCopy: () -> Void
    let onShare: () -> Void

    var body: some View {
        HStack {
            if !status.isEmpty {
                Label(status, systemImage: hasShared ? "checkmark.circle.fill" : "exclamationmark.circle")
                    .foregroundStyle(statusColor)
                    .font(.callout)
            }
            Spacer()

            Button(
                hasShared ? String(localized: "Fertig") : String(localized: "Abbrechen"),
                role: .cancel,
                action: onCancel
            )
                .keyboardShortcut(.cancelAction)

            FillActionButton(title: "Kopieren", systemImage: "doc.on.doc", isPrimary: !prefersSharing, action: onCopy)
                .keyboardShortcut(.return, modifiers: .command)
                .help("Ausgefüllten Prompt kopieren (⌘↩)")

            FillActionButton(
                title: "Teilen …",
                systemImage: "square.and.arrow.up",
                isPrimary: prefersSharing,
                action: onShare
            )
                .keyboardShortcut(.return, modifiers: [.command, .shift])
                .help("Ausgefüllten Prompt per Mail, Nachrichten oder AirDrop teilen (⇧⌘↩)")
                .background {
                    SharingPickerAnchor(presenter: sharingPresenter)
                }
        }
        .padding()
    }

    private var statusColor: Color {
        if hasShared { return .green }
        return isWarning ? .orange : .secondary
    }
}
