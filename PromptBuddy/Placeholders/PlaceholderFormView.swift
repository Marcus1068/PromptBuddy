//
//  PlaceholderFormView.swift
//  PromptBuddy
//

import SwiftUI

/// Input fields for a list of placeholder names, with earlier values as suggestions.
struct PlaceholderFormView: View {
    @Environment(LibraryModel.self) private var library
    let names: [String]
    @Binding var values: [String: String]
    @FocusState private var focusedName: String?

    var body: some View {
        ForEach(names, id: \.self) { name in
            PlaceholderField(
                name: name,
                suggestions: library.placeholderHistory(for: name),
                value: binding(for: name),
                focus: $focusedName,
                isLast: name == names.last
            ) {
                focusedName = PlaceholderFocus.name(after: name, in: names)
            }
        }
    }

    private func binding(for name: String) -> Binding<String> {
        Binding {
            values[name, default: ""]
        } set: { value in
            values[name] = value
        }
    }
}
