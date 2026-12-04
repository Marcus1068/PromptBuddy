//
//  HighlightingTextEditor.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// A text editor with Markdown and placeholder highlighting.
///
/// The prompt stores plain text. The editor works on an `AttributedString`
/// copy and only changes its attributes, so typing and the selection aren't disturbed.
struct HighlightingTextEditor: View {
    @Environment(ThemeStore.self) private var themeStore
    @Bindable var prompt: Prompt
    @State private var text: AttributedString
    @State private var selection = AttributedTextSelection()
    @FocusState private var isFocused: Bool

    init(prompt: Prompt) {
        self.prompt = prompt
        _text = State(initialValue: MarkdownHighlighter.highlighted(prompt.content, format: prompt.format))
    }

    var body: some View {
        TextEditor(text: $text, selection: $selection)
            .font(MarkdownHighlighter.baseFont(for: prompt.format, style: themeStore.highlightStyle))
            .scrollContentBackground(.hidden)
            .focused($isFocused)
            .iOSKeyboardDismissal { isFocused = false }
            .padding(.horizontal)
            .task {
                // The initial text was highlighted before the environment was available.
                rehighlight()
            }
            .onChange(of: themeStore.highlightStyle) {
                rehighlight()
            }
            .onChange(of: text) {
                applyEditorChanges()
            }
            .onChange(of: prompt.format) {
                rehighlight()
            }
            .onChange(of: prompt.content) { _, newContent in
                // Changes that didn't come from this editor, for example via CloudKit.
                if newContent != String(text.characters) {
                    text = MarkdownHighlighter.highlighted(
                        newContent,
                        format: prompt.format,
                        style: themeStore.highlightStyle
                    )
                    selection = AttributedTextSelection()
                }
            }
    }

    private func applyEditorChanges() {
        let plainText = String(text.characters)
        if plainText != prompt.content {
            prompt.content = plainText
            prompt.touch()
        }
        rehighlight()
    }

    /// Re-applies the highlighting if it differs, keeping the selection in sync.
    private func rehighlight() {
        let format = prompt.format
        let style = themeStore.highlightStyle
        var highlighted = text
        MarkdownHighlighter.apply(to: &highlighted, format: format, style: style)
        guard highlighted != text else { return }

        text.transform(updating: &selection) { text in
            MarkdownHighlighter.apply(to: &text, format: format, style: style)
        }
    }
}
