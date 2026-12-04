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
                    colorDot(color)
                }
                .tag(color)
            }
        }

        Divider()

        Button("Tag löschen", systemImage: "trash", role: .destructive) {
            library.delete(tag)
        }
    }

    /// A dot in the tag color. iOS draws symbols in menus in the accent color, so the dot is drawn as an image
    /// that keeps its own color there.
    private func colorDot(_ color: TagColor) -> some View {
        #if os(iOS)
        let size = CGSize(width: 16, height: 16)
        return Image(size: size, label: Text(color.displayName)) { context in
            context.fill(Path(ellipseIn: CGRect(origin: .zero, size: size)), with: .color(color.color))
        }
        .renderingMode(.original)
        #else
        Image(systemName: "circle.fill")
            .foregroundStyle(color.color)
        #endif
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
