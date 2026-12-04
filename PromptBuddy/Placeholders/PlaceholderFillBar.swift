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
        // One row where there's room, status above the buttons on iPhone.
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
                }
            }
        }
        .padding()
    }
}
