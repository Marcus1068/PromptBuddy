//
//  SinglePromptEmptyContent.swift
//  PromptBuddyWidgets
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

/// The single prompt widget before a prompt is chosen, or after the chosen one was deleted.
struct SinglePromptEmptyContent: View {
    let isLockScreen: Bool
    /// Whether a prompt was chosen but has since been deleted.
    let isPromptDeleted: Bool

    var body: some View {
        VStack(alignment: .leading) {
            Label("Ein Prompt", systemImage: isPromptDeleted ? "exclamationmark.triangle" : "text.bubble")
                .font(.caption)
                .bold()
                .foregroundStyle(.tint)
            Text(message)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var message: LocalizedStringResource {
        switch (isPromptDeleted, isLockScreen) {
        case (true, true):
            "Prompt gelöscht. Anderen in den Widget-Einstellungen wählen."
        case (true, false):
            "Dieser Prompt wurde gelöscht. Halte das Widget gedrückt und wähle einen anderen."
        case (false, true):
            "Prompt in den Widget-Einstellungen wählen."
        case (false, false):
            "Halte das Widget gedrückt und wähle einen Prompt."
        }
    }
}
