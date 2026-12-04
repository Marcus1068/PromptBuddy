//
//  PromptWidgetRow.swift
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
import WidgetKit

/// One prompt in a list widget. A tap copies it, with a checkmark to confirm; a prompt with placeholders opens
/// the app to fill them in.
struct PromptWidgetRow: View {
    let item: WidgetPromptItem
    let isCopied: Bool

    var body: some View {
        PromptWidgetAction(item: item) {
            HStack {
                Image(systemName: isCopied ? "checkmark.circle.fill" : (item.isFavorite ? "star.fill" : "text.bubble"))
                    .foregroundStyle(isCopied ? AnyShapeStyle(.green) : AnyShapeStyle(.tint))
                    .contentTransition(.symbolEffect(.replace))
                Text(item.title)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if item.hasPlaceholders {
                    Image(systemName: "curlybraces")
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Mit Platzhaltern")
                }
            }
            .font(.subheadline)
        }
        .accessibilityLabel(accessibilityLabel)
    }

    private var accessibilityLabel: String {
        if isCopied { return "\(item.title), kopiert" }
        return item.hasPlaceholders ? "\(item.title) ausfüllen" : "\(item.title) kopieren"
    }
}
