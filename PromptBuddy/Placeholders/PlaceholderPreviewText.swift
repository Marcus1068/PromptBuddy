//
//  PlaceholderPreviewText.swift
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

/// The prompt text with filled-in values marked green and open placeholders in the theme's placeholder color.
struct PlaceholderPreviewText: View {
    @Environment(ThemeStore.self) private var themeStore
    let segments: [PlaceholderSegment]
    let values: [String: String]

    var body: some View {
        Text(attributedText)
            .textSelection(.enabled)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var attributedText: AttributedString {
        var result = AttributedString()
        for segment in segments {
            switch segment {
            case .text(let string):
                result += AttributedString(string)
            case .placeholder(let name, let original):
                let value = values[name, default: ""].trimmingCharacters(in: .whitespacesAndNewlines)
                var part = AttributedString(value.isEmpty ? original : value)
                let color = value.isEmpty ? themeStore.palette.placeholder : Color.green
                part.foregroundColor = color
                part.backgroundColor = color.opacity(0.15)
                result += part
            }
        }
        return result
    }
}
