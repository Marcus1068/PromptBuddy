//
//  PlaceholderFillBar.swift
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
