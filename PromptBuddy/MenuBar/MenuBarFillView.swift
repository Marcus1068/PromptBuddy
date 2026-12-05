//
//  MenuBarFillView.swift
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

/// Placeholder input inside the menu bar window.
struct MenuBarFillView: View {
    let prompt: Prompt
    @Binding var values: [String: String]
    let onCopy: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Button("Zurück", systemImage: "chevron.backward", action: onCancel)
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                Text(prompt.displayTitle)
                    .font(.headline)
                    .lineLimit(1)
            }

            Form {
                PlaceholderFormView(definitions: prompt.placeholderDefinitions, values: $values)
            }
            .formStyle(.grouped)

            Button("Kopieren", systemImage: "doc.on.doc", action: onCopy)
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
}
