//
//  FillShareButton.swift
//  PromptBuddyiOS
//

import SwiftUI

/// The share button of the fill-in dialog on iPhone and iPad: the system share sheet with the filled-in text.
/// iOS doesn't report whether sharing finished, so the use is counted when the button is tapped.
struct FillShareButton: View {
    let isPrimary: Bool
    let text: String
    let subject: String
    let onShared: (String?) -> Void

    var body: some View {
        if isPrimary {
            shareLink
                .buttonStyle(.borderedProminent)
        } else {
            shareLink
        }
    }

    private var shareLink: some View {
        ShareLink(item: text, subject: Text(subject)) {
            Label("Teilen …", systemImage: "square.and.arrow.up")
        }
        .simultaneousGesture(TapGesture().onEnded { onShared(nil) })
    }
}
