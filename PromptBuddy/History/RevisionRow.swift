//
//  RevisionRow.swift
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

/// A version in the history list: when it was kept, its title and how much differs from the current text.
struct RevisionRow: View {
    let revision: PromptRevision
    let current: PromptSnapshot

    var body: some View {
        let counts = TextDiff.changeCounts(of: TextDiff.lines(from: revision.content, to: current.content))
        VStack(alignment: .leading) {
            Text(revision.createdAt.formatted(date: .abbreviated, time: .shortened))
                .font(.headline)
            HStack {
                Text(revision.title.isEmpty ? String(localized: "Ohne Titel") : revision.title)
                    .lineLimit(1)
                Spacer()
                if counts.added > 0 {
                    Text(verbatim: "+\(counts.added)")
                        .foregroundStyle(.green)
                }
                if counts.removed > 0 {
                    Text(verbatim: "−\(counts.removed)")
                        .foregroundStyle(.red)
                }
            }
            .font(.callout)
            .foregroundStyle(.secondary)
            .monospacedDigit()
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(Text("Zeilen hinzugefügt: \(counts.added), entfernt: \(counts.removed)"))
    }
}
