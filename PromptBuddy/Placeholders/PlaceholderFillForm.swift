//
//  PlaceholderFillForm.swift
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

/// The input fields of the fill-in dialog. On narrow screens it also contains the preview.
struct PlaceholderFillForm: View {
    @Bindable var model: PlaceholderFillModel
    let showsPreview: Bool

    var body: some View {
        Form {
            Section {
                PlaceholderFormView(definitions: model.definitions, values: $model.values)
            } header: {
                Text("Platzhalter")
            } footer: {
                Text("\(model.filledCount) von \(model.names.count) ausgefüllt")
                    .foregroundStyle(.secondary)
            }
            Section {
                Toggle("Werte für nächstes Mal merken", isOn: $model.remembersValues)
            }
            if showsPreview {
                Section("Vorschau") {
                    PlaceholderPreviewText(segments: model.segments, values: model.values)
                }
            }
        }
        .formStyle(.grouped)
    }
}
