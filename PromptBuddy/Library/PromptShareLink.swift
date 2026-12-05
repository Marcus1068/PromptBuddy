//
//  PromptShareLink.swift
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

/// Opens the standard macOS share menu (Mail, Messages, AirDrop, Notes, …) for a prompt.
/// The prompt text is shared as plain text; the title becomes the subject where supported, for example in Mail.
///
/// Prompts with placeholders open the fill-in dialog first, so the shared text contains the values.
struct PromptShareLink: View {
    @Environment(LibraryModel.self) private var library
    let prompt: Prompt

    var body: some View {
        Group {
            if prompt.placeholders.isEmpty {
                ShareLink(
                    "Teilen …",
                    item: prompt.expandedContent,
                    subject: Text(prompt.displayTitle)
                )
            } else {
                Button("Teilen …", systemImage: "square.and.arrow.up") {
                    library.share(prompt)
                }
            }
        }
        .disabled(prompt.content.isEmpty)
        .help("Prompt per Mail, Nachrichten oder AirDrop teilen")
    }
}
