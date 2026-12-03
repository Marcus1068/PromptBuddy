//
//  PromptStatusBar.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Word and character counts below the editor.
struct PromptStatusBar: View {
    let prompt: Prompt

    var body: some View {
        HStack {
            Text("\(wordCount, format: .number) Wörter")
            Text("\(prompt.content.count, format: .number) Zeichen")
            if !prompt.placeholders.isEmpty {
                Label("\(prompt.placeholders.count) Platzhalter", systemImage: "curlybraces")
            }
            Spacer()
            Text("Geändert \(prompt.updatedAt, format: .relative(presentation: .named))")
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .padding(.horizontal)
        .padding(.vertical, 6)
        .glassEffect(in: .capsule)
    }

    private var wordCount: Int {
        prompt.content.split(whereSeparator: \.isWhitespace).count
    }
}
