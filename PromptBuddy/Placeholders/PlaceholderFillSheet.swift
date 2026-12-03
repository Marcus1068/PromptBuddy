//
//  PlaceholderFillSheet.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Asks for placeholder values, shows a preview and copies the filled-in prompt.
struct PlaceholderFillSheet: View {
    @Environment(LibraryModel.self) private var library
    @Environment(\.dismiss) private var dismiss
    let prompt: Prompt
    @State private var values: [String: String] = [:]

    var body: some View {
        NavigationStack {
            Form {
                Section("Platzhalter") {
                    PlaceholderFormView(names: prompt.placeholders, values: $values)
                }
                Section("Vorschau") {
                    Text(PlaceholderParser.fill(prompt.content, with: values))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .formStyle(.grouped)
            .navigationTitle(prompt.displayTitle)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen", role: .cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kopieren", systemImage: "doc.on.doc") {
                        library.copy(prompt, filledWith: values)
                        dismiss()
                    }
                    .keyboardShortcut(.defaultAction)
                }
            }
        }
        .frame(minWidth: 480, minHeight: 420)
        .onAppear {
            values = library.rememberedPlaceholderValues(for: prompt.placeholders)
        }
    }
}
