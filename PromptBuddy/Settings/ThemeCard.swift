//
//  ThemeCard.swift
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

/// A selectable theme in Settings: a miniature window, name and description.
struct ThemeCard: View {
    let theme: AppTheme
    let isSelected: Bool
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading) {
                ThemeThumbnail(palette: theme.palette)

                HStack(alignment: .firstTextBaseline) {
                    Text(theme.displayName)
                        .font(.callout)
                        .bold()
                    Spacer()
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(theme.palette.accent)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                Text(theme.summary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .padding(8)
            .background(.background.secondary, in: .rect(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(
                        isSelected ? AnyShapeStyle(theme.palette.accent) : AnyShapeStyle(.separator),
                        lineWidth: isSelected ? 2.5 : 1
                    )
            }
            .scaleEffect(isHovering && !isSelected ? 1.02 : 1)
            .contentShape(.rect(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .animation(.snappy, value: isHovering)
        .animation(.snappy, value: isSelected)
        .accessibilityLabel(theme.displayName)
        .accessibilityHint(theme.summary)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    HStack {
        ThemeCard(theme: .aurora, isSelected: true) {}
        ThemeCard(theme: .sunset, isSelected: false) {}
    }
    .padding()
    .frame(width: 400)
}
