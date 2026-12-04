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
    /// The filled-in text and title to share.
    let shareText: String
    let shareSubject: String
    let onCancel: () -> Void
    let onCopy: () -> Void
    /// Called after sharing, with the service name where the platform reports it (Mac only).
    let onShared: (String?) -> Void

    var body: some View {
        // One row where there's room, status above the buttons on iPhone, buttons stacked where even that is
        // too narrow.
        ViewThatFits(in: .horizontal) {
            HStack {
                PlaceholderFillStatus(status: status, isWarning: isWarning, hasShared: hasShared)
                Spacer()
                PlaceholderFillButtons(
                    hasShared: hasShared,
                    prefersSharing: prefersSharing,
                    shareText: shareText,
                    shareSubject: shareSubject,
                    onCancel: onCancel,
                    onCopy: onCopy,
                    onShared: onShared
                )
                // Titles stay on one line; when they don't fit, the next layout takes over.
                .fixedSize()
            }
            VStack(alignment: .leading) {
                PlaceholderFillStatus(status: status, isWarning: isWarning, hasShared: hasShared)
                HStack {
                    Spacer()
                    PlaceholderFillButtons(
                        hasShared: hasShared,
                        prefersSharing: prefersSharing,
                        shareText: shareText,
                        shareSubject: shareSubject,
                        onCancel: onCancel,
                        onCopy: onCopy,
                        onShared: onShared
                    )
                    .fixedSize()
                }
            }
            // Buttons on top of each other when even one row of buttons is too wide, such as on the outer screen
            // of an iPhone Duo with large text. ViewThatFits takes the last choice when none fits, so without
            // this one the button titles would wrap.
            VStack(alignment: .leading) {
                PlaceholderFillStatus(status: status, isWarning: isWarning, hasShared: hasShared)
                VStack {
                    PlaceholderFillButtons(
                        hasShared: hasShared,
                        prefersSharing: prefersSharing,
                        shareText: shareText,
                        shareSubject: shareSubject,
                        onCancel: onCancel,
                        onCopy: onCopy,
                        onShared: onShared
                    )
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding()
    }
}
