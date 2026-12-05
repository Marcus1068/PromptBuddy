//
//  DiffLineView.swift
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

/// A line of a comparison, marked red when it was removed and green when it was added.
struct DiffLineView: View {
    let line: DiffLine

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(verbatim: marker)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Text(line.text.isEmpty ? " " : line.text)
                .strikethrough(line.kind == .removed)
                .textSelection(.enabled)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(background)
        .accessibilityLabel(accessibilityText)
    }

    private var marker: String {
        switch line.kind {
        case .unchanged: " "
        case .added: "+"
        case .removed: "−"
        }
    }

    private var background: Color {
        switch line.kind {
        case .unchanged: .clear
        case .added: .green.opacity(0.18)
        case .removed: .red.opacity(0.18)
        }
    }

    private var accessibilityText: Text {
        switch line.kind {
        case .unchanged: Text(line.text)
        case .added: Text("Hinzugefügt: \(line.text)")
        case .removed: Text("Entfernt: \(line.text)")
        }
    }
}
