//
//  CodeReadView.swift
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

import SwiftUI

/// A read-only view of source code with line numbers. Long lines scroll sideways instead of wrapping, so the
/// numbers stay next to their lines.
struct CodeReadView: View {
    @Environment(ThemeStore.self) private var themeStore
    let text: String
    let format: PromptFormat
    /// The current search text, whose matches get a yellow background.
    var searchText = ""

    var body: some View {
        let lines = CodeLines.lines(of: highlighted)

        ScrollView([.vertical, .horizontal]) {
            Grid(alignment: .leadingFirstTextBaseline, verticalSpacing: 0) {
                ForEach(lines.enumerated(), id: \.offset) { index, line in
                    GridRow {
                        Text(index + 1, format: .number.grouping(.never))
                            .font(CodeHighlighter.font)
                            .foregroundStyle(.tertiary)
                            .gridColumnAlignment(.trailing)
                            .accessibilityHidden(true)
                        // An empty line still needs the height of one, or the numbers would overlap.
                        Text(line.characters.isEmpty ? AttributedString(" ") : line)
                            .font(CodeHighlighter.font)
                            .fixedSize()
                    }
                }
            }
            .textSelection(.enabled)
            .padding(.horizontal)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var highlighted: AttributedString {
        var text = MarkdownHighlighter.highlighted(self.text, format: format, style: themeStore.highlightStyle)
        SearchHighlighter.apply(to: &text, query: searchText)
        return text
    }
}

#Preview {
    CodeReadView(
        text: "import SwiftUI\n\n// A greeting\nstruct Greeting: View {\n    let name = \"Welt\"\n}",
        format: .swift
    )
    .environment(ThemeStore())
    .frame(width: 500, height: 300)
}
