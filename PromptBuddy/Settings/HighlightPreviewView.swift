//
//  HighlightPreviewView.swift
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
