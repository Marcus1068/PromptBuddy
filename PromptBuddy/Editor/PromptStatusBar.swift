//
//  PromptStatusBar.swift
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

import SwiftData
import SwiftUI

/// Word and character counts below the editor.
///
/// Uses one line where it fits. Otherwise the date moves below the counts, and at the largest
/// text sizes everything is stacked, so nothing is cut off.
struct PromptStatusBar: View {
    let prompt: Prompt
    /// The line of the text cursor, shown for source code.
    var cursorLine = 1

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                PromptStatusCounts(prompt: prompt, cursorLine: cursorLine)
                Spacer()
                changeDate
            }
            .padding(.horizontal)
            .padding(.vertical, 6)
            .glassEffect(in: .capsule)

            VStack(alignment: .leading) {
                HStack {
                    PromptStatusCounts(prompt: prompt, cursorLine: cursorLine)
                }
                changeDate
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .glassEffect(in: .rect(cornerRadius: 16))

            VStack(alignment: .leading) {
                PromptStatusCounts(prompt: prompt, cursorLine: cursorLine)
                changeDate
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .glassEffect(in: .rect(cornerRadius: 16))
        }
        .lineLimit(1)
        .font(.caption)
        .foregroundStyle(.secondary)
    }

    private var changeDate: Text {
        Text("Geändert \(prompt.updatedAt, format: .relative(presentation: .named))")
    }
}
