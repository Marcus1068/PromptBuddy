//
//  SharingPickerPresenter.swift
//  PromptBuddy
//
//  Copyright (C) 2026 Marcus Deuß
//  SPDX-License-Identifier: GPL-3.0-or-later
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.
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
