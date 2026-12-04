//
//  HighlightingTextEditor.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// A text editor with Markdown and placeholder highlighting. Matches of the current search are marked as well.
///
/// The prompt stores plain text. The editor works on an `AttributedString`
/// copy and only changes its attributes, so typing and the selection aren't disturbed.
struct HighlightingTextEditor: View {
    @Environment(ThemeStore.self) private var themeStore
    @Environment(LibraryModel.self) private var library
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
            .onChange(of: library.searchText) {
                rehighlight()
            }
            .onChange(of: prompt.content) { _, newContent in
                // Changes that didn't come from this editor, for example via CloudKit.
                if newContent != String(text.characters) {
                    var highlighted = AttributedString(newContent)
                    highlight(&highlighted)
                    text = highlighted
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
        var highlighted = text
        highlight(&highlighted)
        guard highlighted != text else { return }

        text.transform(updating: &selection) { text in
            highlight(&text)
        }
    }

    /// The Markdown highlighting, then the search matches on top, so a match inside a placeholder is still yellow.
    private func highlight(_ text: inout AttributedString) {
        MarkdownHighlighter.apply(to: &text, format: prompt.format, style: themeStore.highlightStyle)
        SearchHighlighter.apply(to: &text, query: library.searchText)
    }
}
