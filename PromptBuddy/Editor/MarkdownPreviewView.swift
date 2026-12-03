//
//  MarkdownPreviewView.swift
//  PromptBuddy
//

import SwiftUI

/// A read-only rendering of the Markdown text with inline formatting.
struct MarkdownPreviewView: View {
    let text: String

    var body: some View {
        ScrollView {
            Text(rendered)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
        }
    }

    private var rendered: AttributedString {
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        return (try? AttributedString(markdown: text, options: options)) ?? AttributedString(text)
    }
}
