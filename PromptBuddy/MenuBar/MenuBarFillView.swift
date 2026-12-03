//
//  MenuBarFillView.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Placeholder input inside the menu bar window.
struct MenuBarFillView: View {
    let prompt: Prompt
    @Binding var values: [String: String]
    let onCopy: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Button("Zurück", systemImage: "chevron.backward", action: onCancel)
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                Text(prompt.displayTitle)
                    .font(.headline)
                    .lineLimit(1)
            }

            Form {
                PlaceholderFormView(names: prompt.placeholders, values: $values)
            }
            .formStyle(.grouped)

            Button("Kopieren", systemImage: "doc.on.doc", action: onCopy)
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
}
