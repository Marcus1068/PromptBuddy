//
//  PlaceholderHistoryMenu.swift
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

/// Earlier values of a placeholder as a menu. Used on iPhone and iPad, which have no
/// text field suggestions like the Mac.
struct PlaceholderHistoryMenu: View {
    let suggestions: [String]
    @Binding var value: String

    var body: some View {
        Menu("Letzte Werte", systemImage: "clock.arrow.circlepath") {
            ForEach(suggestions, id: \.self) { suggestion in
                Button(suggestion) {
                    value = suggestion
                }
            }
        }
        .labelStyle(.iconOnly)
    }
}
