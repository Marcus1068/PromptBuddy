//
//  PlaceholderFillForm.swift
//  PromptBuddy
//

import SwiftUI

/// The input fields of the fill-in dialog. On narrow screens it also contains the preview.
struct PlaceholderFillForm: View {
    @Bindable var model: PlaceholderFillModel
    let showsPreview: Bool

    var body: some View {
        Form {
            Section {
                PlaceholderFormView(names: model.names, values: $model.values)
            } header: {
                Text("Platzhalter")
            } footer: {
                Text("\(model.filledCount) von \(model.names.count) ausgefüllt")
                    .foregroundStyle(.secondary)
            }
            Section {
                Toggle("Werte für nächstes Mal merken", isOn: $model.remembersValues)
            }
            if showsPreview {
                Section("Vorschau") {
                    PlaceholderPreviewText(segments: model.segments, values: model.values)
                }
            }
        }
        .formStyle(.grouped)
    }
}
