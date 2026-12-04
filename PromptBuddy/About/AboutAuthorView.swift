//
//  AboutAuthorView.swift
//  PromptBuddy
//

import SwiftUI

/// The author line in the About window.
struct AboutAuthorView: View {
    var body: some View {
        VStack {
            Text("Entwickelt von")
                .font(.caption)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
            Text(AppInfo.author)
                .font(.title3)
                .bold()
            #if os(iOS)
            Text("Mit SwiftUI, SwiftData und CloudKit für iPad und iPhone gebaut")
                .font(.caption)
                .foregroundStyle(.secondary)
            #else
            Text("Mit SwiftUI, SwiftData und CloudKit für macOS gebaut")
                .font(.caption)
                .foregroundStyle(.secondary)
            #endif
        }
        .padding()
        .frame(maxWidth: .infinity)
        .glassEffect(in: .rect(cornerRadius: 16))
    }
}
