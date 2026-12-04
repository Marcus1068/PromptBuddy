//
//  PromptInspectorForm.swift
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

/// Details about a prompt: dates, usage, placeholders and the sequences it belongs to.
struct PromptInspectorForm: View {
    @Environment(LibraryModel.self) private var library
    let prompt: Prompt

    var body: some View {
        Form {
            Section("Informationen") {
                LabeledContent("Erstellt") {
                    Text(prompt.createdAt, format: .dateTime.day().month().year().hour().minute())
                }
                LabeledContent("Geändert") {
                    Text(prompt.updatedAt, format: .dateTime.day().month().year().hour().minute())
                }
                LabeledContent("Verwendet") {
                    Text("\(prompt.useCount)×")
                }
                if let lastUsedAt = prompt.lastUsedAt {
                    LabeledContent("Zuletzt verwendet") {
                        Text(lastUsedAt, format: .relative(presentation: .named))
                    }
                }
            }

            Section("Platzhalter") {
                if prompt.placeholders.isEmpty {
                    Text("Schreibe {{Name}} in den Text, um beim Kopieren nach einem Wert gefragt zu werden.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(prompt.placeholders, id: \.self) { name in
                        Label(name, systemImage: "curlybraces")
                    }
                }
            }

            Section("Abläufe") {
                let memberships = prompt.sequenceMemberships
                if memberships.isEmpty {
                    Text("Dieser Prompt gehört zu keinem Ablauf.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(memberships, id: \.sequence.persistentModelID) { membership in
                        Button {
                            library.reveal(membership.sequence, stepNumber: membership.stepNumber)
                        } label: {
                            LabeledContent(membership.sequence.displayName) {
                                Text("Schritt \(membership.stepNumber)")
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .formStyle(.grouped)
    }
}
