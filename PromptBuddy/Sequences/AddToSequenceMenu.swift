//
//  AddToSequenceMenu.swift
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

/// Menu that adds a prompt as the last step of an existing or new sequence.
struct AddToSequenceMenu: View {
    @Environment(LibraryModel.self) private var library
    @Query(sort: \PromptSequence.name) private var sequences: [PromptSequence]
    let prompt: Prompt

    var body: some View {
        Menu("Zu Ablauf hinzufügen", systemImage: "list.number") {
            ForEach(sequences) { sequence in
                Button(sequence.displayName) {
                    library.append(prompt, to: sequence)
                }
            }
            if !sequences.isEmpty {
                Divider()
            }
            Button("Neuer Ablauf mit diesem Prompt") {
                let sequence = library.createSequence(select: false)
                library.append(prompt, to: sequence)
            }
        }
    }
}
