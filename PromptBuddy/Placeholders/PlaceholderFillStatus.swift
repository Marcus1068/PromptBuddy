//
//  PlaceholderFillStatus.swift
//  PromptBuddy
//

import SwiftUI

/// The status message of the fill-in dialog: a warning, or the confirmation after sharing.
struct PlaceholderFillStatus: View {
    let status: String
    let isWarning: Bool
    let hasShared: Bool

    var body: some View {
        if !status.isEmpty {
            Label(status, systemImage: hasShared ? "checkmark.circle.fill" : "exclamationmark.circle")
                .foregroundStyle(color)
                .font(.callout)
        }
    }

    private var color: Color {
        if hasShared { return .green }
        return isWarning ? .orange : .secondary
    }
}
