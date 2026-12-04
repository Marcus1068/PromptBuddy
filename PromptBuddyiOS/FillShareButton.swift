//
//  FillShareButton.swift
//  PromptBuddyiOS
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
