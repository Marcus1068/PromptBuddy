//
//  PromptStatusBar.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Word and character counts below the editor.
///
/// Uses one line where it fits. Otherwise the date moves below the counts, and at the largest
/// text sizes everything is stacked, so nothing is cut off.
struct PromptStatusBar: View {
    let prompt: Prompt

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                PromptStatusCounts(prompt: prompt)
                Spacer()
                changeDate
            }
            .padding(.horizontal)
            .padding(.vertical, 6)
            .glassEffect(in: .capsule)

            VStack(alignment: .leading) {
                HStack {
                    PromptStatusCounts(prompt: prompt)
                }
                changeDate
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .glassEffect(in: .rect(cornerRadius: 16))

            VStack(alignment: .leading) {
                PromptStatusCounts(prompt: prompt)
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
