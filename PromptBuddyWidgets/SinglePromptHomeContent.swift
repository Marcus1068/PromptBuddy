//
//  SinglePromptHomeContent.swift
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

/// The single prompt widget on the Home Screen or desktop: title, start of the text and what a tap does.
struct SinglePromptHomeContent: View {
    let item: WidgetPromptItem
    let isCopied: Bool

    var body: some View {
        VStack(alignment: .leading) {
            Image(systemName: item.hasPlaceholders ? "curlybraces" : "text.bubble")
                .foregroundStyle(.tint)
            Text(item.title)
                .font(.headline)
                .lineLimit(2)
            Text(item.content)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(3)
            Spacer(minLength: 0)
            SinglePromptActionLabel(hasPlaceholders: item.hasPlaceholders, isCopied: isCopied)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
