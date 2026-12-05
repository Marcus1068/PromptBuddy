//
//  PromptListEmptyView.swift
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

/// Shown when the prompt list has no entries.
struct PromptListEmptyView: View {
    let isSearching: Bool
    var isTrash = false

    var body: some View {
        if isSearching {
            ContentUnavailableView.search
        } else if isTrash {
            ContentUnavailableView {
                Label("Papierkorb ist leer", systemImage: "trash")
            } description: {
                let days = PromptTrash.retentionDays
                Text("Gelöschte Prompts bleiben \(days) Tage hier, bevor sie endgültig verschwinden.")
            }
        } else {
            ContentUnavailableView {
                Label("Keine Prompts", systemImage: "text.bubble")
            } description: {
                #if os(iOS)
                Text(
                    """
                    Tippe auf das Stift-Symbol, um einen neuen Prompt anzulegen, \
                    oder füge Text mit „Einsetzen“ aus der Zwischenablage ein.
                    """
                )
                #else
                Text(
                    """
                    Lege mit ⌘N einen neuen Prompt an, füge Text mit ⇧⌘V aus der Zwischenablage ein \
                    oder ziehe .md- und .txt-Dateien hierher.
                    """
                )
                #endif
            }
        }
    }
}
