//
//  PromptListEmptyText.swift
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

/// What the prompts widget says when it has no prompts to show.
struct PromptListEmptyText: View {
    let source: WidgetPromptSource
    let hasTag: Bool

    var body: some View {
        Group {
            switch source {
            case .favorites:
                Text("Markiere Prompts als Favorit, damit sie hier erscheinen.")
            case .recentlyUsed:
                Text("Kopierte Prompts erscheinen hier.")
            case .tag:
                if hasTag {
                    Text("Kein Prompt hat diesen Tag.")
                } else {
                    Text("Wähle in den Widget-Einstellungen einen Tag.")
                }
            }
        }
        .font(.caption)
        .foregroundStyle(.secondary)
    }
}
