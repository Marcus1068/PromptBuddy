//
//  MarkdownPreviewView.swift
//  PromptBuddy
//

import SwiftUI

/// A read-only rendering of the Markdown text with inline formatting. Matches of the search are marked.
struct MarkdownPreviewView: View {
    let text: String
    /// The current search text, whose matches get a yellow background.
    var searchText = ""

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
        var rendered = (try? AttributedString(markdown: text, options: options)) ?? AttributedString(text)
        // Marked after rendering, so a match spanning formatting like "**Kern**aussage" is found as shown.
        SearchHighlighter.apply(to: &rendered, query: searchText)
        return rendered
    }
}
