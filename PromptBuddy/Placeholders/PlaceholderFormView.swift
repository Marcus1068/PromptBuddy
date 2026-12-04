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

/// Input fields for a list of placeholder names, with earlier values as suggestions.
struct PlaceholderFormView: View {
    @Environment(LibraryModel.self) private var library
    let names: [String]
    @Binding var values: [String: String]
    @FocusState private var focusedName: String?

    var body: some View {
        ForEach(names, id: \.self) { name in
            PlaceholderField(
                name: name,
                suggestions: library.placeholderHistory(for: name),
                value: binding(for: name),
                focus: $focusedName,
                isLast: name == names.last
            ) {
                focusedName = PlaceholderFocus.name(after: name, in: names)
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
