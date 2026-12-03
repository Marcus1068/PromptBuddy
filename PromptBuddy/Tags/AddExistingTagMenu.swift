//
//  AddExistingTagMenu.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// A menu of all existing tags the prompt doesn't have yet. Choosing one assigns it.
struct AddExistingTagMenu: View {
    @Environment(LibraryModel.self) private var library
    let prompt: Prompt
    let tags: [PromptTag]

    var body: some View {
        Menu {
            ForEach(tags) { tag in
                Button {
                    library.addTag(named: tag.name, to: prompt)
                } label: {
                    Label {
                        Text(tag.name)
                    } icon: {
                        Image(systemName: "tag.fill")
                            .foregroundStyle(tag.color.color)
                    }
                }
            }
        } label: {
            Label("Vorhandenen Tag hinzufügen", systemImage: "tag")
                .labelStyle(.iconOnly)
        }
        .menuStyle(.button)
        .buttonStyle(.borderless)
        .menuIndicator(.hidden)
        .fixedSize()
        .disabled(tags.isEmpty)
        .help(tags.isEmpty ? Text("Alle Tags sind bereits zugewiesen") : Text("Vorhandenen Tag hinzufügen"))
    }
}
