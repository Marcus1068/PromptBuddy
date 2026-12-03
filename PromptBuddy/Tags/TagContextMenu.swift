//
//  TagContextMenu.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Context menu for a tag in the sidebar: rename, change color, delete.
struct TagContextMenu: View {
    @Environment(LibraryModel.self) private var library
    let tag: PromptTag
    let onRename: () -> Void

    var body: some View {
        Button("Umbenennen …", systemImage: "pencil", action: onRename)

        Picker("Farbe", selection: colorBinding) {
            ForEach(TagColor.allCases) { color in
                Label {
                    Text(color.displayName)
                } icon: {
                    Image(systemName: "circle.fill")
                        .foregroundStyle(color.color)
                }
                .tag(color)
            }
        }

        Divider()

        Button("Tag löschen", systemImage: "trash", role: .destructive) {
            library.delete(tag)
        }
    }

    private var colorBinding: Binding<TagColor> {
        Binding {
            tag.color
        } set: { color in
            tag.color = color
            library.save()
        }
    }
}
