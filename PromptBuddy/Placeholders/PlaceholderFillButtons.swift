//
//  PlaceholderFillButtons.swift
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
