//
//  PlaceholderPreviewText.swift
//  PromptBuddy
//

import SwiftUI

/// The prompt text with filled-in values marked green and open placeholders in the theme's placeholder color.
struct PlaceholderPreviewText: View {
    @Environment(ThemeStore.self) private var themeStore
    let segments: [PlaceholderSegment]
    let values: [String: String]

    var body: some View {
        Text(attributedText)
            .textSelection(.enabled)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var attributedText: AttributedString {
        var result = AttributedString()
        for segment in segments {
            switch segment {
            case .text(let string):
                result += AttributedString(string)
            case .placeholder(let name, let original):
                let value = values[name, default: ""].trimmingCharacters(in: .whitespacesAndNewlines)
                var part = AttributedString(value.isEmpty ? original : value)
                let color = value.isEmpty ? themeStore.palette.placeholder : Color.green
                part.foregroundColor = color
                part.backgroundColor = color.opacity(0.15)
                result += part
            }
        }
        return result
    }
}
