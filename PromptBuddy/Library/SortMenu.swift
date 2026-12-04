//
//  SortMenu.swift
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

/// Toolbar menu to choose the sort order of the prompt list.
struct SortMenu: View {
    @Environment(LibraryModel.self) private var library

    var body: some View {
        @Bindable var library = library

        Menu("Sortieren", systemImage: "arrow.up.arrow.down") {
            Picker("Sortieren nach", selection: $library.sortOrder) {
                ForEach(PromptSortOrder.allCases) { order in
                    Text(order.displayName).tag(order)
                }
            }
            .pickerStyle(.inline)

            Picker("Reihenfolge", selection: $library.sortAscending) {
                Text("Aufsteigend").tag(true)
                Text("Absteigend").tag(false)
            }
            .pickerStyle(.inline)
        }
        .help("Sortierung ändern")
    }
}
