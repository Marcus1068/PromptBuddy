//
//  PlaceholderFillPreview.swift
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

/// The live preview column of the fill-in dialog.
struct PlaceholderFillPreview: View {
    let model: PlaceholderFillModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Vorschau")
                        .font(.headline)
                    Spacer()
                    TokenEstimateText(text: model.filledText)
                        .font(.caption)
                }
                .foregroundStyle(.secondary)
                PlaceholderPreviewText(segments: model.segments, values: model.values)
            }
            .padding()
        }
    }
}
