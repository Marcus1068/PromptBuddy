//
//  PlaceholderFormView.swift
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

/// Input fields for placeholders: a picker for placeholders with options, otherwise a text field with earlier values
/// as suggestions.
struct PlaceholderFormView: View {
    @Environment(LibraryModel.self) private var library
    let definitions: [PlaceholderDefinition]
    @Binding var values: [String: String]
    @FocusState private var focusedName: String?

    /// The names of the text fields, so Return skips pickers.
    private var textFieldNames: [String] {
        definitions.filter { !$0.isChoice }.map(\.name)
    }

    var body: some View {
        ForEach(definitions, id: \.name) { definition in
            if definition.isChoice {
                PlaceholderChoiceField(definition: definition, value: binding(for: definition.name))
            } else {
                PlaceholderField(
                    name: definition.name,
                    suggestions: library.placeholderHistory(for: definition.name),
                    value: binding(for: definition.name),
                    focus: $focusedName,
                    isLast: definition.name == textFieldNames.last
                ) {
                    focusedName = PlaceholderFocus.name(after: definition.name, in: textFieldNames)
                }
            }
        }
    }

    private func binding(for name: String) -> Binding<String> {
        Binding {
            values[name, default: ""]
        } set: { value in
            values[name] = value
        }
    }
}
