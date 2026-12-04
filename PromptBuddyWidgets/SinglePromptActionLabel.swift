//
//  SinglePromptActionLabel.swift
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

/// Says what a tap on the single prompt widget does, or confirms the copy.
struct SinglePromptActionLabel: View {
    let hasPlaceholders: Bool
    let isCopied: Bool

    var body: some View {
        Group {
            if isCopied {
                Label("Kopiert", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else if hasPlaceholders {
                Label("Ausfüllen", systemImage: "square.and.pencil")
                    .foregroundStyle(.tint)
            } else {
                Label("Kopieren", systemImage: "doc.on.doc")
                    .foregroundStyle(.tint)
            }
        }
        .font(.caption)
        .bold()
        .contentTransition(.symbolEffect(.replace))
    }
}
