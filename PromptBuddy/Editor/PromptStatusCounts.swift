//
//  PromptStatusCounts.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// The word, character and placeholder counts of the status bar, without a container,
/// so the status bar can lay them out in a row or a column.
struct PromptStatusCounts: View {
    let prompt: Prompt

    var body: some View {
        Text("\(wordCount) Wörter")
        Text("\(prompt.content.count) Zeichen")
        if !prompt.placeholders.isEmpty {
            Label("\(prompt.placeholders.count) Platzhalter", systemImage: "curlybraces")
        }
    }

    private var wordCount: Int {
        prompt.content.split(whereSeparator: \.isWhitespace).count
    }
}
