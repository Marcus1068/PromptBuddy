//
//  PlaceholderField.swift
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

/// The input for one placeholder. Paths get a file picker and accept dropped files,
/// web addresses are checked, and earlier values are offered as suggestions.
///
/// On the Mac the form shows the text field's title as the label. iOS forms don't,
/// so the name is added as an explicit label there.
struct PlaceholderField: View {
    let name: String
    let suggestions: [String]
    @Binding var value: String
    /// The focused placeholder of the form, so Return can move on to the next field.
    var focus: FocusState<String?>.Binding
    /// Whether this is the last field, whose Return key hides the keyboard instead.
    var isLast: Bool
    /// Runs when Return is pressed in the field.
    var onReturn: () -> Void

    var body: some View {
        #if os(iOS)
        LabeledContent {
            inputRow
        } label: {
            Text(name)
        }
        #else
        inputRow
        #endif
    }

    private var inputRow: PlaceholderInputRow {
        PlaceholderInputRow(
            name: name,
            suggestions: suggestions,
            value: $value,
            focus: focus,
            isLast: isLast,
            onReturn: onReturn
        )
    }
}
