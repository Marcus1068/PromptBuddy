//
//  PlaceholderFillPreview.swift
//  PromptBuddy
//

import SwiftUI

/// The live preview column of the fill-in dialog.
struct PlaceholderFillPreview: View {
    let model: PlaceholderFillModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                Text("Vorschau")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                PlaceholderPreviewText(segments: model.segments, values: model.values)
            }
            .padding()
        }
    }
}
