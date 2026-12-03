//
//  HighlightPreviewView.swift
//  PromptBuddy
//

import SwiftUI

/// A sample prompt rendered with the given highlight style.
struct HighlightPreviewView: View {
    let style: HighlightStyle

    var body: some View {
        Text(MarkdownHighlighter.highlighted(Self.sample, format: .markdown, style: style))
            .frame(maxWidth: .infinity, alignment: .leading)
            .textSelection(.enabled)
            .animation(.smooth, value: style)
    }

    private static let sample = String(localized: """
        # Code-Review
        Prüfe den folgenden **{{Sprache}}**-Code auf:
        - Lesbarkeit und *Benennung*
        - mögliche Fehler
        > Bleib konstruktiv und nenne Beispiele.
        Beginne mit `func main()` und lies [die Richtlinien](https://swift.org).
        """, comment: "Sample Markdown prompt in the editor settings. Keep the Markdown syntax and {{placeholder}}.")
}

#Preview {
    HighlightPreviewView(style: .standard)
        .padding()
}
