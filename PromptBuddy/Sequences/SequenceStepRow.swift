//
//  SequenceStepRow.swift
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

/// One step of a sequence with its number, drawn larger than the text so the order stands out.
struct SequenceStepRow: View {
    let step: SequenceStep
    let number: Int

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            StepNumberIcon(number: number)
            VStack(alignment: .leading) {
                Text(step.prompt?.displayTitle ?? String(localized: "Gelöschter Prompt"))
                    .font(.headline)
                    .lineLimit(1)
                if let preview = step.prompt?.previewText, !preview.isEmpty {
                    Text(preview)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
        }
    }
}

#Preview {
    let container = PreviewSampleData.makeContainer()
    let sequences = (try? container.mainContext.fetch(FetchDescriptor<PromptSequence>())) ?? []
    VStack(alignment: .leading) {
        ForEach(sequences.first?.orderedSteps ?? [], id: \.persistentModelID) { step in
            SequenceStepRow(step: step, number: step.position + 1)
        }
    }
    .padding()
    .modelContainer(container)
    .frame(width: 340)
}
