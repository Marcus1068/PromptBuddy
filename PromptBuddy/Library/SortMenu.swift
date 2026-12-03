//
//  SortMenu.swift
//  PromptBuddy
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
