//
//  ThemedRowBackground.swift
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

/// A milky card behind a list row, so text stays readable while the theme gradient shows around it.
/// A selected row is filled with the accent color, because a custom row background replaces the system highlight
/// while the row still shows its text in white.
struct ThemedRowBackground: View {
    var isSelected = false

    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(.background.opacity(0.55)))
            .padding(.vertical, 2)
            .padding(.horizontal, 6)
    }
}

#Preview {
    VStack {
        ThemedRowBackground()
        ThemedRowBackground(isSelected: true)
    }
    .frame(width: 300, height: 140)
    .background(.orange.gradient)
}
