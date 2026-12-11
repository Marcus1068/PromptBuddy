//
//  MetadataSuggestionBar.swift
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

/// The suggested title and tags below the title, as buttons that take over one suggestion each.
struct MetadataSuggestionBar: View {
    @Environment(LibraryModel.self) private var library
    let model: MetadataSuggestionModel
    let prompt: Prompt

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Image(systemName: "sparkles")
                .foregroundStyle(.tint)
                .accessibilityHidden(true)

            switch model.state {
            case .hidden:
                EmptyView()
            case .loading:
                ProgressView()
                    .controlSize(.small)
                Text("Vorschläge entstehen auf deinem Gerät …")
                    .foregroundStyle(.secondary)
            case .failed(let message):
                Text(message)
                    .foregroundStyle(.secondary)
            case .ready(let suggestion):
                MetadataSuggestionChips(suggestion: suggestion, prompt: prompt)
            }

            Spacer(minLength: 0)

            Button("Vorschläge schließen", systemImage: "xmark.circle.fill") {
                model.dismiss()
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)
            .foregroundStyle(.secondary)
        }
        .font(.callout)
    }
}
