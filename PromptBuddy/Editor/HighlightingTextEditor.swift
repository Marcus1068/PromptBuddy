//
//  HighlightingTextEditor.swift
//  PromptBuddy
//
//  Copyright (C) 2026 Marcus Deuß
//  SPDX-License-Identifier: GPL-3.0-or-later
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.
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
    /// The 1-based line of the text cursor, kept up to date for source code.
    @Binding var cursorLine: Int
    @State private var text: AttributedString
    @State private var selection = AttributedTextSelection()
    @FocusState private var isFocused: Bool

    init(prompt: Prompt, cursorLine: Binding<Int>) {
        self.prompt = prompt
        _cursorLine = cursorLine
        _text = State(initialValue: MarkdownHighlighter.highlighted(prompt.content, format: prompt.format))
    }

    var body: some View {
        TextEditor(text: $text, selection: $selection)
            .font(MarkdownHighlighter.baseFont(for: prompt.format, style: themeStore.highlightStyle))
            .scrollContentBackground(.hidden)
            .autocorrectionDisabled(prompt.format.isCode)
            #if os(iOS)
            .textInputAutocapitalization(prompt.format.isCode ? .never : nil)
            #endif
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
            .onChange(of: selection) {
                updateCursorLine()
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
            if let language = CodeLanguageDetector.formatAfterPaste(
                previous: prompt.content,
                new: plainText,
                current: prompt.format
            ) {
                prompt.format = language
            }
            prompt.content = plainText
            prompt.touch()
        }
        rehighlight()
    }

    /// Counts the lines up to the start of the selection. Only source code shows the line, so prose skips it.
    private func updateCursorLine() {
        guard prompt.format.isCode else { return }
        let index = switch selection.indices(in: text) {
        case .insertionPoint(let point): point
        case .ranges(let ranges): ranges.ranges.first?.lowerBound ?? text.startIndex
        }
        cursorLine = CodeLines.line(at: index, in: text)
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
