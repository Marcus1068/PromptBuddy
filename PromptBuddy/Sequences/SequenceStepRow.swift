//
//  SequenceStepRow.swift
//  PromptBuddy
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
        ForEach(sequences.first?.orderedSteps ?? []) { step in
            SequenceStepRow(step: step, number: step.position + 1)
        }
    }
    .padding()
    .modelContainer(container)
    .frame(width: 340)
}
