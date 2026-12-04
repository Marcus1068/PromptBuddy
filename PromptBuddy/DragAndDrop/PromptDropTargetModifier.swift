//
//  PromptDropTargetModifier.swift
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

/// Accepts prompts dropped on a sidebar row and highlights the row while a prompt hovers over it.
struct PromptDropTargetModifier: ViewModifier {
    @Environment(LibraryModel.self) private var library
    let target: PromptDropTarget
    @State private var isTargeted = false

    func body(content: Content) -> some View {
        content
            .dropDestination(for: PromptDragItem.self) { items, _ in
                library.drop(items, on: target)
            } isTargeted: { isTargeted = $0 }
            .overlay {
                if isTargeted {
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(.tint, lineWidth: 2)
                        .padding(-4)
                }
            }
    }
}

extension View {
    /// Lets prompts be dropped on this sidebar row.
    func promptDropTarget(_ target: PromptDropTarget) -> some View {
        modifier(PromptDropTargetModifier(target: target))
    }
}
