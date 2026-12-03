//
//  PromptInspectorView.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Details about a prompt: dates, usage, placeholders and the sequences it belongs to.
struct PromptInspectorView: View {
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
