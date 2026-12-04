//
//  PlaceholderField.swift
//  PromptBuddy
//

import SwiftUI

/// The input for one placeholder. Paths get a file picker and accept dropped files,
/// web addresses are checked, and earlier values are offered as suggestions.
///
/// On the Mac the form shows the text field's title as the label. iOS forms don't,
/// so the name is added as an explicit label there.
struct PlaceholderField: View {
    let name: String
    let suggestions: [String]
    @Binding var value: String

    var body: some View {
        #if os(iOS)
        LabeledContent {
            PlaceholderInputRow(name: name, suggestions: suggestions, value: $value)
        } label: {
            Text(name)
        }
        #else
        PlaceholderInputRow(name: name, suggestions: suggestions, value: $value)
        #endif
    }
}
