//
//  PromptContextMenu.swift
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

/// Context menu for a prompt in the list.
struct PromptContextMenu: View {
    @Environment(LibraryModel.self) private var library
    let prompt: Prompt

    var body: some View {
        if prompt.isTrashed {
            TrashedPromptContextMenu(prompt: prompt)
        } else {
            Button("Kopieren", systemImage: "doc.on.doc") {
                library.copy(prompt)
            }
            Button("Als Codeblock kopieren", systemImage: "chevron.left.forwardslash.chevron.right") {
                library.copyAsCodeBlock(prompt)
            }
            PromptShareLink(prompt: prompt)
            Button(
                prompt.isFavorite
                    ? String(localized: "Aus Favoriten entfernen")
                    : String(localized: "Zu Favoriten hinzufügen"),
                systemImage: prompt.isFavorite ? "star.slash" : "star"
            ) {
                library.toggleFavorite(prompt)
            }
            AddToSequenceMenu(prompt: prompt)
            Button("Duplizieren", systemImage: "plus.square.on.square") {
                library.duplicate(prompt)
            }
            Button("Exportieren …", systemImage: "square.and.arrow.up") {
                library.export([prompt])
            }
            Button("Drucken …", systemImage: "printer") {
                PrintController.printDocument(PrintDocument(prompt: prompt))
            }
            Divider()
            Button("In den Papierkorb", systemImage: "trash", role: .destructive) {
                library.moveToTrash(prompt)
            }
        }
    }
}
