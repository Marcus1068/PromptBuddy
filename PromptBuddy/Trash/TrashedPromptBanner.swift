//
//  TrashedPromptBanner.swift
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

/// Tells that a prompt lies in the trash and when it will be deleted for good.
struct TrashedPromptBanner: View {
    let prompt: Prompt

    var body: some View {
        Label {
            Text(message)
        } icon: {
            Image(systemName: "trash")
        }
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .glassEffect(in: .rect(cornerRadius: 16))
    }

    private var message: String {
        guard let deletedAt = prompt.deletedAt else { return "" }
        let days = PromptTrash.daysRemaining(forDeletionAt: deletedAt)
        return days == 0
            ? String(localized: "Dieser Prompt liegt im Papierkorb und wird demnächst endgültig gelöscht.")
            : String(localized: "Dieser Prompt liegt im Papierkorb und wird in \(days) Tagen endgültig gelöscht.")
    }
}
