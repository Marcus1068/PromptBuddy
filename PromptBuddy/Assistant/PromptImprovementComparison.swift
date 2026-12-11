//
//  PromptImprovementComparison.swift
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

/// The notes, a warning about lost placeholders, and the line-by-line comparison of a suggestion.
struct PromptImprovementComparison: View {
    let model: PromptImprovementModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                if let changes = model.improvement?.changes, !changes.isEmpty {
                    VStack(alignment: .leading) {
                        ForEach(changes, id: \.self) { change in
                            Label(change, systemImage: "sparkles")
                        }
                    }
                    .font(.callout)
                }

                if !model.missingReferences.isEmpty {
                    Label(
                        "Im Vorschlag fehlt: \(model.missingReferences.formatted(.list(type: .and)))",
                        systemImage: "exclamationmark.triangle.fill"
                    )
                    .foregroundStyle(.orange)
                    .font(.callout)
                }

                if model.hasChanges {
                    Text("Rot steht nur im Original, grün nur im Vorschlag.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(model.diffLines.enumerated(), id: \.offset) {
                            DiffLineView(line: $0.element)
                        }
                    }
                    .font(.body.monospaced())
                } else {
                    Text("Das Sprachmodell hat nichts zu verbessern gefunden.")
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
    }
}
