//
//  SequenceStepRow.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// One step of a sequence with its number.
struct SequenceStepRow: View {
    let step: SequenceStep
    let number: Int

    var body: some View {
        Label {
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
        } icon: {
            StepNumberIcon(number: number)
        }
    }
}
