//
//  InspectorSheetHeader.swift
//  PromptBuddy
//

import SwiftUI

/// The title and Done button above the inspector when it appears as a sheet on iPhone.
struct InspectorSheetHeader: View {
    /// Runs when Done is tapped.
    var onDone: () -> Void

    var body: some View {
        HStack {
            Text("Informationen")
                .font(.headline)
            Spacer()
            Button("Fertig", action: onDone)
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}
