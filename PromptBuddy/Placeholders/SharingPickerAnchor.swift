//
//  SharingPickerAnchor.swift
//  PromptBuddy
//

import AppKit
import SwiftUI

/// An invisible view that gives `SharingPickerPresenter` a place to attach the share menu.
struct SharingPickerAnchor: NSViewRepresentable {
    let presenter: SharingPickerPresenter

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        presenter.anchorView = view
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        presenter.anchorView = nsView
    }
}
