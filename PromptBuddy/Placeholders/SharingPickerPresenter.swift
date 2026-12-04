//
//  SharingPickerPresenter.swift
//  PromptBuddy
//

import AppKit

/// Shows the macOS share menu next to a view and reports whether a service was chosen.
///
/// SwiftUI's `ShareLink` has no way to tell when sharing happened, which the fill-in dialog needs
/// to count the use and remember the entered values.
final class SharingPickerPresenter: NSObject, NSSharingServicePickerDelegate {
    /// The view the menu is attached to. Set by `SharingPickerAnchor`.
    weak var anchorView: NSView?
    private var subject = ""
    private var onChoose: ((String) -> Void)?

    /// Shows the share menu for `text`. `onChoose` gets the name of the chosen service, for example "Mail".
    func present(text: String, subject: String, onChoose: @escaping (String) -> Void) {
        guard let anchorView else { return }
        self.subject = subject
        self.onChoose = onChoose
        let picker = NSSharingServicePicker(items: [text])
        picker.delegate = self
        picker.show(relativeTo: anchorView.bounds, of: anchorView, preferredEdge: .minY)
    }

    func sharingServicePicker(_ picker: NSSharingServicePicker, didChoose service: NSSharingService?) {
        guard let service else { return }
        service.subject = subject
        onChoose?(service.title)
        onChoose = nil
    }
}
