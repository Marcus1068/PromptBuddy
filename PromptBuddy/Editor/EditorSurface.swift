//
//  EditorSurface.swift
//  PromptBuddy
//

import SwiftUI

/// A softly raised sheet of paper for the editor, so the text stays readable over the theme background.
struct EditorSurface<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(.vertical)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(.background.opacity(0.85), in: .rect(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(.separator.opacity(0.6))
            }
            .shadow(color: .black.opacity(0.08), radius: 14, y: 6)
    }
}

#Preview {
    EditorSurface {
        Text(verbatim: "Hallo")
    }
    .padding()
    .frame(width: 400, height: 300)
}
