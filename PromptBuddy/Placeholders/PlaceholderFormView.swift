//
//  PlaceholderFormView.swift
//  PromptBuddy
//

import SwiftUI

/// Text fields for a list of placeholder names.
struct PlaceholderFormView: View {
    let names: [String]
    @Binding var values: [String: String]

    var body: some View {
        ForEach(names, id: \.self) { name in
            TextField(name, text: binding(for: name), axis: .vertical)
                .lineLimit(1...4)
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
