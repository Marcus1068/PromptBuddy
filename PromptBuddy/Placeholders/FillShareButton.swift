//
//  FillShareButton.swift
//  PromptBuddy
//

import SwiftUI

/// The share button of the fill-in dialog on the Mac. It uses the AppKit share menu,
/// which reports the chosen service, so the dialog can show "Shared via Mail".
struct FillShareButton: View {
    let isPrimary: Bool
    let text: String
    let subject: String
    let onShared: (String?) -> Void
    @State private var presenter = SharingPickerPresenter()

    var body: some View {
        FillActionButton(title: "Teilen …", systemImage: "square.and.arrow.up", isPrimary: isPrimary) {
            presenter.present(text: text, subject: subject) { serviceName in
                onShared(serviceName)
            }
        }
        .background {
            SharingPickerAnchor(presenter: presenter)
        }
    }
}
