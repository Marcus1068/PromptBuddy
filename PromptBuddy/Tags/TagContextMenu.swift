//
//  TagContextMenu.swift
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
